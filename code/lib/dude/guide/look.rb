require_relative 'pages'
require_relative 'reject'
require_relative 'sheet'
require_relative 'term'

module Dude
  module Guide
    module Look
      private

      def get(request, reply)
        return enter(request, reply) if request.path == '/'
        return term(request, reply) if Term.file?(request.path)
        return matrix(request, reply) if request.path == Server::PAGE
        return asset(request, reply) if @pages.asset?(request.path)

        raise Reject, 404
      end

      def term(request, reply)
        inside(request)
        type = Term.type(request.path)
        reply.send(200, Term.read(request.path), 'Content-Type' => type)
      end

      def matrix(request, reply)
        inside(request)
        html = Sheet.new(@pages.frame, book).html
        reply.send(200, html, 'Content-Type' => Pages::TYPES['.html'])
      end

      def book = @book ||= @parts.call

      def asset(request, reply)
        inside(request)
        body = @pages.asset(request.path)
        reply.send(200, body, 'Content-Type' => @pages.type(request.path))
      end

      def enter(request, reply)
        cookie = @pass.swap(request.query['token'])
        inside(request) unless cookie
        headers = { 'Location' => Server::PAGE, 'Set-Cookie' => cookie }
        reply.send(302, '', headers.compact)
      end
    end
  end
end
