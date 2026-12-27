require 'webrick'
require 'socket'
require 'json'

module Cuke
  class ActivityServer
    @@server = nil
    @@response_data = {}

    def self.start
      return if @@server

      port = free_port
      @@server = build(port)
      add_route
      serve(port)
    end

    def self.build(port)
      WEBrick::HTTPServer.new(
        Port: port,
        AccessLog: [],
        Logger: WEBrick::Log.new('/dev/null')
      )
    end

    def self.add_route
      @@server.mount_proc '/' do |req, res|
        res['Content-Type'] = 'application/json'
        res.body = @@response_data.to_json
      end
    end

    def self.serve(port)
      Thread.new { @@server.start }
      sleep 0.1
      ENV['CLAUDE_ACTIVITY_URL'] = "http://127.0.0.1:#{port}/"
    end

    def self.stop
      if @@server
        @@server.shutdown
        @@server = nil
      end
    end

    def self.free_port
      server = TCPServer.new('127.0.0.1', 0)
      port = server.addr[1]
      server.close
      port
    end
    private_class_method :free_port
  end
end
