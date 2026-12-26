require 'socket'
require_relative 'look'
require_relative 'pass'
require_relative 'prompt'
require_relative 'reject'
require_relative 'reply'
require_relative 'request'
require_relative 'steer'

module Dude
  module Guide
    class Server
      include Look
      include Steer

      HOST = '127.0.0.1'
      PAGE = '/matrix.html'
      ICON = '/favicon.ico'

      def initialize(pages, parts)
        @pages = pages
        @parts = parts
        @door = TCPServer.new(HOST, 0)
        @host = "#{HOST}:#{@door.addr[1]}"
        @pass = Pass.new(@door.addr[1])
      end

      def prompt = @prompt ||= Prompt.new

      def url = "http://#{@host}/?token=#{@pass.token}"

      def call
        prompt
        loop { Thread.new(accept) { |io| serve(io) } }
      end

      def stop
        prompt.stop
        @door.close
      end

      private

      def accept
        @door.accept
      rescue Errno::ECONNABORTED then retry
      rescue Errno::EMFILE, Errno::ENFILE
        sleep 0.1
        retry
      end

      def serve(io)
        speak(io, Reply.new(io))
      rescue IOError, SystemCallError
        nil
      ensure
        io.close
      end

      def speak(io, reply)
        answer(Request.new(io), io, reply)
      rescue Reject => e
        reply.send(e.status, e.message, e.headers)
      end

      def answer(request, io, reply)
        check(request)
        return reply.done if request.verb == 'GET' && request.path == ICON
        return get(request, reply) if request.verb == 'GET'
        raise Reject, 405 unless request.verb == 'POST'

        post(request, io, reply)
      end

      def check(request)
        origin = request['origin']
        raise Reject, 403 unless request['host'] == @host
        raise Reject, 403 if origin && origin != "http://#{@host}"
        raise Reject, 403 if request.verb == 'POST' && !origin
      end

      def inside(request)
        raise Reject, 403 unless @pass.holds?(request['cookie'])
      end
    end
  end
end
