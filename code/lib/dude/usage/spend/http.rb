require 'net/http'

module Dude
  module Usage
    module Spend
      class Http
        Client = Net::HTTP
        Get = Net::HTTP::Get
        Success = Net::HTTPSuccess

        def initialize(net = Client)
          @net = net
        end

        def get(uri, headers)
          text(session(uri).request(Get.new(uri.path, headers)))
        end

        def session(uri)
          http = @net.new(uri.hostname, uri.port)
          http.use_ssl = true
          http
        end

        def text(reply)
          reply.body if reply.is_a?(Success)
        end
      end
    end
  end
end
