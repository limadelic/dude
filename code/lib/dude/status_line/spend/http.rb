require 'net/http'

module Dude
  module StatusLine
    module Spend
      class Http
        def get(uri, headers)
          text(session(uri).request(Net::HTTP::Get.new(uri.path, headers)))
        end

        def session(uri)
          http = Net::HTTP.new(uri.hostname, uri.port)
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
