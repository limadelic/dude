require_relative '../../spec_helper'
require 'dude/pomo/launcher'

describe Dude::Pomo::Launcher do
  include RR::DSL

  before { mock(Dude::Shell).background(described_class::NAME) }

  it('starts the timer in the background') { described_class.new.start { nil } }
end
