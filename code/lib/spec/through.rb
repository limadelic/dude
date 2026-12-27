module Spec
  class Through
    def call(real, receiver, *args, **opts, &block)
      real.bind_call(receiver, *args, **opts, &block)
    end
  end
end
