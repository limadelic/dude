require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/colored'

describe Dude::Dudes::Lists::Colored do
  include RR::DSL

  let(:sut) { described_class.new(agents, jobs) }
  let(:registry) { Object.new }
  let(:agents) { Object.new }
  let(:jobs) { Object.new }
  let(:colors) { Object.new }
  let(:roster) { { 'fig.finch' => { 'id' => 'sid-1' } } }
  let(:rows) { [{ 'name' => 'plum.finch', 'sessionId' => 'sid-2' }] }
  let(:jobs_list) { [] }
  let(:names) { sut.names(registry) }

  describe '#names' do
    before do
      stub(registry).roster { roster }
      stub(agents).rows('--all') { rows }
      stub(jobs).call { jobs_list }
      stub(Dude::Dudes::Lists::SessionColors).new([]) { colors }
      stub(colors).row_colored? { false }
      stub(colors).colored? { false }
    end

    context 'when a rostered dude is colored' do
      before { stub(colors).row_colored? { true } }

      it 'lists the rostered dude' do
        expect(sut.names(registry)).to eq(['fig.finch'])
      end
    end

    context 'when a rostered dude is live' do
      let(:row) { { 'name' => 'fig.finch', 'sessionId' => 'sid-3' } }
      let(:rows) { [row] }

      it 'reads the color of its live session' do
        mock(colors).row_colored?(roster['fig.finch'], row) { true }
        expect(sut.names(registry)).to eq(['fig.finch'])
      end
    end

    context 'when a live dude has a colored session' do
      before { stub(colors).colored? { true } }

      it 'lists the live dude' do
        expect(sut.names(registry)).to eq(['plum.finch'])
      end
    end

    context 'when a live row is asked by its session id' do
      before { mock(colors).colored?('sid-2') { true } }

      it('asks by session id') { expect(names).to eq(['plum.finch']) }
    end

    context 'when another row stands first' do
      let(:fig) { { 'name' => 'fig.finch', 'sessionId' => 'sid-3' } }
      let(:rows) { [{ 'name' => 'plum.finch', 'sessionId' => 'sid-2' }, fig] }
      before { mock(colors).row_colored?(roster['fig.finch'], fig) { true } }

      it('uses the row of the dude') { expect(names).to eq(['fig.finch']) }
    end

    context 'when a job runs' do
      let(:jobs_list) { [{ sessionId: 'sid-9', color: 'red' }] }
      before do
        mock(Dude::Dudes::Lists::SessionColors).new(jobs_list) { colors }
      end

      it('gives the jobs to SessionColors') { expect(names).to eq([]) }
    end

    context 'when no dude is colored' do
      it 'lists no dude' do
        expect(sut.names(registry)).to eq([])
      end
    end
  end

  describe 'with the default arguments' do
    let(:sut) { described_class.new }
    let(:color) { 'red' }
    let(:job) { { sessionId: 'sid-2', color: color } }

    before do
      stub(registry).roster { roster }
      mock(Dude::Loops::Agents).new { agents }
      mock(Dude::Job::Reader).new { jobs }
      stub(agents).rows('--all') { rows }
      stub(jobs).call { [job] }
    end

    it('takes rows from Loops::Agents') { expect(names).to eq(['plum.finch']) }

    context 'when the job color is the default' do
      let(:color) { 'default' }

      it('takes jobs from Job::Reader') { expect(names).to eq([]) }
    end
  end
end
