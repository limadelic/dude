require 'net/http'
require 'openssl'
require 'timeout'
require 'uri'
require 'zlib'

module Dude
  module Guide
    class Download
      URL = URI('https://xvcd.org/matrix.html')
      BYTES = 10 * 1024 * 1024
      WAIT = 2
      LIMIT = 5
      Page = Struct.new(:text, :etag)
      Over = Class.new(StandardError)
      NET = [
        Timeout::Error, SocketError, SystemCallError, IOError, EOFError,
        OpenSSL::OpenSSLError
      ]
      BAD = [
        Over, ArgumentError, Zlib::Error, Net::ProtocolError,
        Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError
      ]

      def initialize(etag = nil, url = URL, limit = LIMIT)
        @etag = etag
        @url = url
        @limit = limit
      end

      def call
        Timeout.timeout(@limit) { fetch }
      rescue *NET
        :net
      rescue *BAD
        :bad
      end

      private

      def fetch
        http.start do |net|
          found = nil
          net.request(get) { |res| found = reply(res) }
          found
        end
      end

      def http
        net = Net::HTTP.new(@url.host, @url.port)
        net.use_ssl = @url.scheme == 'https'
        net.verify_mode = OpenSSL::SSL::VERIFY_PEER
        limits(net)
      end

      def limits(net)
        net.open_timeout = net.read_timeout = WAIT
        net.max_retries = 0
        net
      end

      def get
        Net::HTTP::Get.new(@url).tap do |req|
          req['User-Agent'] = 'dude'
          req['Accept-Encoding'] = 'identity'
          req['If-None-Match'] = @etag if @etag
        end
      end

      def reply(res)
        case res.code
        when '304' then :not_changed
        when '200' then page(res)
        else :bad
        end
      end

      def page(res)
        return :bad unless res.content_type == 'text/html'
        return :bad if res['Content-Encoding']

        text = body(res)
        cut(res, text)
        text.valid_encoding? ? Page.new(text, res['ETag']) : :bad
      end

      def body(res)
        text = String.new
        res.read_body do |chunk|
          raise Over, 'over 10 MB' if (text << chunk).bytesize > BYTES
        end
        text.force_encoding(Encoding::UTF_8)
      end

      def cut(res, text)
        return unless res.content_length
        raise EOFError, 'cut short' if text.bytesize != res.content_length
      end
    end
  end
end
