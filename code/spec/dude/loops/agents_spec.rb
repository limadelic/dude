require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/agents'

describe Dude::Loops::Agents do
  include RR::DSL

  context 'when claude is not on the PATH' do
    before do
      stub(Open3).capture2('claude', 'agents', '--json') { raise Errno::ENOENT, 'claude' }
    end

    it 'raises Missing' do
      expect { described_class.new.rows }
        .to raise_error(Dude::Silo::Claude::Missing)
    end
  end
end
