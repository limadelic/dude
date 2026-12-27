require_relative '../../spec_helper'
require 'dude/pomo/launcher'

describe Dude::Pomo::Launcher do
  include RR::DSL

  before do
    stub(Process).fork { 42 }
    mock(Process).detach(42)
  end

  it 'detaches the process it forks' do
    described_class.new.start { nil }
  end
end
