require_relative '../spec_helper'
require_relative '../../lib/dude/linter'

describe Dude::Linter, '.run' do
  include RR::DSL

  let(:cli) { Object.new }

  before do
    require 'eli'
    mock(::Eli::CLI).new(['pr', 'walter']) { cli }
    mock(cli).run { 1 }
  end

  it('gives back the answer of the cli') do
    expect(described_class.run(['pr', 'walter'])).to eq(1)
  end
end
