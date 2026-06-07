import Foundation
import NIOCore
import NIOPosix
import NIOHTTP1

final class HTTPServer: Sendable {
    let host: String
    let port: Int
    let router: Router

    init(host: String, port: Int, router: Router) {
        self.host = host
        self.port = port
        self.router = router
    }

    func run() async throws {
        let group = MultiThreadedEventLoopGroup.singleton

        let serverChannel = try await ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .serverChannelOption(.socketOption(.so_reuseaddr), value: 1)
            .bind(host: host, port: port) { channel in
                channel.eventLoop.makeCompletedFuture {
                    try channel.pipeline.syncOperations.configureHTTPServerPipeline(
                        withPipeliningAssistance: false,
                        withErrorHandling: true
                    )
                    return try NIOAsyncChannel<HTTPServerRequestPart, HTTPServerResponsePart>(
                        wrappingChannelSynchronously: channel
                    )
                }
            }

        try await serverChannel.executeThenClose { inbound, _ in
            try await withThrowingTaskGroup(of: Void.self) { group in
                for try await connectionChannel in inbound {
                    group.addTask {
                        await self.handleConnection(connectionChannel)
                    }
                }
            }
        }
    }

    private func handleConnection(
        _ channel: NIOAsyncChannel<HTTPServerRequestPart, HTTPServerResponsePart>
    ) async {
        do {
            try await channel.executeThenClose { inbound, outbound in
                var head: HTTPRequestHead?
                var bodyBuffer = ByteBuffer()

                for try await part in inbound {
                    switch part {
                    case .head(let h):
                        head = h
                        bodyBuffer.clear()
                    case .body(var buf):
                        bodyBuffer.writeBuffer(&buf)
                    case .end:
                        guard let requestHead = head else { continue }

                        let bodyData: Data?
                        if bodyBuffer.readableBytes > 0 {
                            bodyData = Data(bodyBuffer.readableBytesView)
                        } else {
                            bodyData = nil
                        }

                        let request = Request(head: requestHead, body: bodyData)
                        let response = await self.router.handle(request)

                        var responseHead = HTTPResponseHead(
                            version: requestHead.version,
                            status: response.status
                        )
                        responseHead.headers = response.headers
                        responseHead.headers.replaceOrAdd(name: "Connection", value: "close")

                        try await outbound.write(.head(responseHead))
                        if let bodyData = response.body, !bodyData.isEmpty {
                            var buf = ByteBufferAllocator().buffer(capacity: bodyData.count)
                            buf.writeBytes(bodyData)
                            try await outbound.write(.body(.byteBuffer(buf)))
                        }
                        try await outbound.write(.end(nil))
                    }
                }
            }
        } catch {
            // connection closed or read error — expected in normal operation
        }
    }
}
