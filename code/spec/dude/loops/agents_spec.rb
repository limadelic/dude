require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/agents'

describe Dude::Loops::Agents do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:missing) { Dude::Dudes::Claude::Missing }
  let(:status) { Object.new }

  context 'when claude is not on the PATH' do
    let(:go) { sut.rows }

    before do
      stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
        raise Errno::ENOENT, 'claude'
      end
    end

    it('raises Missing') { expect { go }.to raise_error(missing) }
  end

  context 'when claude prints text on two lines' do
    let(:go) { sut.rows('--all') }

    before do
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) do
        ["oops\nmore\n", status]
      end
    end

    it('raises Missing') { expect { go }.to raise_error(missing, 'oops more') }
  end

  context 'when claude prints nothing' do
    let(:go) { sut.rows('--all') }
    let(:text) { 'claude agents failed' }

    before do
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) do
        ['', status]
      end
    end

    it('raises Missing') { expect { go }.to raise_error(missing, text) }
  end

  context 'when a row has no pid or a null pid' do
    let(:out) {
      JSON.generate(
        [
          { 'name' => 'wren', 'state' => 'blocked' },
          { 'name' => 'lark', 'pid' => nil },
          { 'name' => 'tern', 'pid' => 7 }
        ]
      )
    }
    let(:names) { sut.rows.map { |row| row['name'] } }
    let(:all) { sut.rows('--all') }

    before do
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--json'
      ) { [out, status] }
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) { [out, status] }
    end

    it('leaves out the rows with no pid') { expect(names).to eq(['tern']) }
    it('keeps every row with --all') { expect(all.size).to eq(3) }
  end
end
