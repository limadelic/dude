require_relative 'reject'

module Dude
  module Guide
    module Steer
      STEER = { '/keys' => :keys, '/size' => :size }

      private

      def post(request, io, reply)
        inside(request)
        return prompt.call(request.form, io, reply) if request.path == '/run'

        step = STEER.fetch(request.path) { raise Reject, 404 }
        prompt.public_send(step, request.form)
        reply.done
      end
    end
  end
end
