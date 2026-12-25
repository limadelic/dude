require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/account_band'

describe Dude::StatusLine::AccountBand do
  include RR::DSL

  let(:account) { Object.new }
  let(:sut) { described_class.new(account) }
  let(:map_json) { File.expand_path('~/.claude/dude/accounts.json') }

  def write_map(map)
    stub(JSON).load_file(map_json) { map }
  end

  context 'with an email that starts with a key' do
    before do
      stub(account).email { 'ham@example.test' }
      write_map('ham@' => '🐹', 'mus@' => '🐭')
    end

    it 'returns the emoji of the key' do
      expect(sut.call).to eq('🐹')
    end

    it 'returns the emoji of the other key' do
      stub(account).email { 'mus@example.test' }

      expect(sut.call).to eq('🐭')
    end
  end

  context 'with two keys that match' do
    before do
      stub(account).email { 'ham@example.test' }
      write_map('ham' => '🐹', 'ham@' => '🐭')
    end

    it 'returns the emoji of the first key' do
      expect(sut.call).to eq('🐹')
    end
  end

  context 'with an email that matches no key' do
    before do
      stub(account).email { 'zed@example.test' }
      write_map('ham@' => '🐹')
    end

    it 'returns nil' do
      expect(sut.call).to be_nil
    end
  end

  context 'without a map file' do
    before do
      stub(account).email { 'ham@example.test' }
      stub(JSON).load_file(map_json) { raise Errno::ENOENT, map_json }
    end

    it 'returns nil' do
      expect(sut.call).to be_nil
    end
  end

  context 'without an email' do
    before do
      stub(account).email { nil }
    end

    it 'returns nil' do
      expect(sut.call).to be_nil
    end
  end
end
