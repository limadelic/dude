module Dude
  module Guide
    class Reply
      TEXT = 'text/plain; charset=utf-8'
      POLICY = [
        "default-src 'self'", "script-src 'self'",
        "style-src 'self' 'unsafe-inline'", "img-src 'self' https://xvcd.org",
        "font-src 'self'", "object-src 'none'", "base-uri 'none'",
        "form-action 'self'", "frame-ancestors 'none'"
      ].join('; ')
      WORDS = {
        200 => 'OK', 204 => 'No Content', 302 => 'Found', 400 => 'Bad Request',
        403 => 'Forbidden', 404 => 'Not Found', 405 => 'Method Not Allowed',
        408 => 'Request Timeout', 409 => 'Conflict', 410 => 'Gone',
        411 => 'Length Required', 413 => 'Content Too Large',
        422 => 'Unprocessable Content', 428 => 'Precondition Required',
        431 => 'Request Header Fields Too Large', 503 => 'Service Unavailable'
      }

      def initialize(io)
        @io = io
      end

      def send(status, body = '', headers = {})
        size = { 'Content-Length' => body.bytesize }
        @io.write(head(status, size.merge(headers)), body)
      end

      def done = @io.write(head(204))

      def stream(headers = {})
        chunked = { 'Transfer-Encoding' => 'chunked' }
        @io.write(head(200, chunked.merge(headers)))
        yield self
        @io.write("0\r\n\r\n")
      end

      def <<(text)
        @io.write(text.bytesize.to_s(16), "\r\n", text, "\r\n")
        self
      end

      private

      def head(status, headers = {})
        lines = safety.merge(headers).map { |name, value| line(name, value) }
        ["HTTP/1.1 #{status} #{WORDS[status]}", *lines, '', ''].join("\r\n")
      end

      def line(name, value)
        raise ArgumentError, "bad header #{name}" if /[\r\n]/.match?(value.to_s)

        "#{name}: #{value}"
      end

      def safety
        {
          'Content-Type' => TEXT, 'Connection' => 'close',
          'Content-Security-Policy' => POLICY, 'Cache-Control' => 'no-store',
          'Referrer-Policy' => 'no-referrer',
          'X-Content-Type-Options' => 'nosniff'
        }
      end
    end
  end
end
