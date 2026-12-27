require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/hold'

describe Dude::Dudes::Talk::Hold do
  include RR::DSL

  let(:jobs) { Object.new }
  let(:id) { 'live' }
  let(:state) { job(['--dangerously-skip-permissions']) }
  let(:rows) { [row('live')] }
  let(:mode) { 'default' }
  let(:init) do
    "#{JSON.generate(type: 'system', subtype: 'init', permissionMode: mode)}\n"
  end
  let(:out) { init }
  let(:sut) { described_class.new('donny', out, rows, jobs) }

  def job(flags)
    JSON.generate(name: 'donny', respawnFlags: flags)
  end

  def row(id, name = 'donny')
    { 'id' => id, 'name' => name, 'state' => 'idle' }
  end

  context 'with the jobs given' do
    before { mock(jobs).read(id) { state } }

    it('holds when the dude has no prompts') { expect(sut.held?).to be true }

    context 'when the dude runs with prompts' do
      let(:state) { job(['--name', 'donny']) }

      it('sends when both run with prompts') { expect(sut.held?).to be false }
    end

    context 'when the mode is given as two entries' do
      let(:state) { job(%w[--permission-mode bypassPermissions]) }

      it('holds') { expect(sut.held?).to be true }
    end

    context 'when the mode is given with an equals sign' do
      let(:state) { job(['--permission-mode=bypassPermissions']) }

      it('holds') { expect(sut.held?).to be true }
    end

    context 'when the mode is another one' do
      let(:state) { job(%w[--permission-mode plan]) }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when the state file is missing' do
      let(:state) { nil }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when the state file is broken' do
      let(:state) { '{not json' }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when the state file is no hash' do
      let(:state) { '[1]' }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when the sender output is no hash' do
      let(:out) { "[1]\n" }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when the state has no flags' do
      let(:state) { JSON.generate(name: 'donny') }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when a row of another dude comes first' do
      let(:rows) { [row('aaa', 'wren'), row('live')] }

      it('holds') { expect(sut.held?).to be true }
    end

    context 'when the sender runs with no prompts' do
      let(:mode) { 'bypassPermissions' }

      it('sends when both have no prompts') { expect(sut.held?).to be false }

      context 'when the dude runs with prompts' do
        let(:state) { job(['--name', 'donny']) }

        it('sends') { expect(sut.held?).to be false }
      end
    end

    context 'when the sender gives no permission mode' do
      let(:init) { "#{JSON.generate(type: 'system', subtype: 'init')}\n" }

      it('sends') { expect(sut.held?).to be false }
    end

    context 'when a blank line comes before the system line' do
      let(:out) { "\n#{init}" }

      it('holds') { expect(sut.held?).to be true }
    end

    context 'when there is no live row' do
      let(:rows) { [] }
      let(:id) { nil }
      let(:state) { nil }

      it('sends') { expect(sut.held?).to be false }
    end

    {
      'in order' => %w[aaa live],
      'reversed' => %w[live aaa]
    }.each do |order, ids|
      context "when two rows have the name, #{order}" do
        let(:rows) { ids.map { |row_id| row(row_id) } }
        let(:id) { nil }
        let(:state) { nil }

        it('sends') { expect(sut.held?).to be false }
      end
    end
  end

  describe '.bypass?' do
    let(:bypassed) { "#{JSON.generate(permissionMode: 'bypassPermissions')}\n" }
    let(:bypass_fn) { described_class.method(:bypass?) }

    it('is true with no prompts') { expect(bypass_fn[bypassed]).to be true }

    it('is false with prompts') { expect(bypass_fn[init]).to be false }
  end

  describe '.first_line' do
    let(:line) { described_class.first_line(text) }

    context 'when the text is blank' do
      let(:text) { " \n" }

      it('is empty') { expect(line).to eq '' }
    end

    context 'when the text has two lines' do
      let(:text) { "one\ntwo\n" }

      it('is the first one') { expect(line).to eq "one\n" }
    end
  end

  context 'with the default jobs' do
    let(:sut) { described_class.new('donny', out, rows) }

    before do
      mock(Dude::Dudes::Talk::Jobs).new { jobs }
      mock(jobs).read(id) { state }
    end

    it('reads the state of the live job') { expect(sut.held?).to be true }
  end
end
