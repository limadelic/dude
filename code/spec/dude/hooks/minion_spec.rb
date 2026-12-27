require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion do
  include RR::DSL

  let(:input) { Object.new }
  let(:sut) { described_class.new('dune.sage', input) }

  def quiet(&)
    stub(input).read(&)
    expect { sut.run }.not_to output.to_stdout
    expect { sut.run }.not_to output.to_stderr
  end

  it('is quiet with broken JSON') { quiet { '{' } }
  it('is quiet with no input') { quiet { '' } }
  it('is quiet with a JSON array') { quiet { '[]' } }
  it('is quiet when it cannot read') { quiet { raise IOError } }
end
