module Dude
  class Refusal < SystemExit
    def initialize(text) = super(1, "failed: #{text}")
  end
end
