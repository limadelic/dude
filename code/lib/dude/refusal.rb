module Dude
  class Refusal < SystemExit
    def initialize(text) = super(1, text)
  end
end
