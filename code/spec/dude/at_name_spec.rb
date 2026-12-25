require_relative '../spec_helper'
require_relative '../../lib/dude/at_name'
require_relative '../../lib/dude/dudes/claude'

describe Dude::AtName do
  include RR::DSL

  %w[rm off ls yolo].each do |word|
    it "refuses the bare command word #{word} before any claude call" do
      dont_allow(Dude::Dudes::Claude).run(anything, anything)
      expect_abort("failed: #{word} is a command, use @#{word}\n") do
        described_class.new(['new', word], %w[yolo]).special
      end
    end
  end
end
