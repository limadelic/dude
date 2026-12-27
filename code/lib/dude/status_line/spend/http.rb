require 'net/http'

module Dude
  module StatusLine
    module Spend
      class Http
        def initialize(net = Net::HTTP)
          @net = net
        end

        def get(uri, headers)
          text(session(uri).request(request(uri, headers)))
        end

        def request(uri, headers) = Net::HTTP::Get.new(uri.path, headers)

        def session(uri)
          http = @net.new(uri.hostname, uri.port)
          http.use_ssl = uri.scheme == 'https'
          http
        end

        def text(reply)
          reply.body if reply.is_a?(Net::HTTPSuccess)
        end
      end
    end
  end
end
