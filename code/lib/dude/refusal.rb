module Dude
  def self.refusal = Refusal

  class Refusal < SystemExit
    def initialize(text) = super(1, text)
  end
end
