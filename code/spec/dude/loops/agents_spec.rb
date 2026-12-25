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
        .to raise_error(Dude::Dudes::Claude::Missing)
    end
  end
  context 'when claude prints text that is not a list' do
    before do
      stub(Open3).capture2('claude', 'agents', '--all', '--json') do
        ["oops\nmore\n", nil]
      end
    end

    it 'raises Missing with the one line claude printed' do
      expect { described_class.new.rows('--all') }
        .to raise_error(Dude::Dudes::Claude::Missing, 'oops more')
    end
  end

  context 'when claude prints nothing' do
    before do
      stub(Open3).capture2('claude', 'agents', '--all', '--json') { ['', nil] }
    end

    it 'raises Missing that says claude agents failed' do
      expect { described_class.new.rows('--all') }
        .to raise_error(Dude::Dudes::Claude::Missing, 'claude agents failed')
    end
  end
end
