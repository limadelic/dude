require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Rule do
  include RR::DSL

  let(:desk) { Object.new }
  let(:own) { Object.new }
  let(:name) { 'reed' }
  let(:tool) { 'Bash' }
  let(:input) { {} }
  let(:data) {
    { 'session_id' => 'sid', 'tool_name' => tool, 'tool_input' => input }
  }
  let(:reason) { described_class.new(desk).reason(data) }

  before do
    stub(desk).name('sid') { name }
    stub(desk).own('reed') { own }
    stub(own).local? { false }
    stub(desk).pictures { [] }
  end

  it('sends the minion') { expect(reason).to eq 'send the minion' }

  context 'when no dude has the session' do
    let(:name) { nil }

    it('is silent') { expect(reason).to be_nil }
  end

  context 'with SendMessage' do
    let(:tool) { 'SendMessage' }

    it('is silent') { expect(reason).to be_nil }
  end

  context 'with its own local' do
    let(:tool) { 'Edit' }

    before { stub(own).local?('Edit', input) { true } }

    it('is silent') { expect(reason).to be_nil }
  end

  context 'with a Read' do
    let(:tool) { 'Read' }
    let(:path) { Object.new }
    let(:free) { true }
    let(:input) { { 'file_path' => 'x.md' } }

    before do
      data['cwd'] = '/work'
      stub(desk).path('x.md', '/work') { path }
      stub(path).free? { free }
    end

    it('is silent for a free path') { expect(reason).to be_nil }

    context 'with another path' do
      let(:free) { false }

      it('asks for less') { expect(reason).to match(/only what you need/) }
    end
  end

  context 'with a Read of a picture' do
    let(:tool) { 'Read' }
    let(:pic) { Object.new }
    let(:input) { { 'file_path' => 'x.png' } }
    let(:pictures) { ['reed'] }
    let(:picture) { true }

    before do
      data['cwd'] = '/work'
      stub(desk).pictures { pictures }
      stub(desk).path('x.png', '/work') { pic }
      stub(pic).free? { false }
      stub(pic).picture? { picture }
    end

    it('is silent for a dude of the pictures') { expect(reason).to be_nil }

    context 'with a dude that is not of the pictures' do
      let(:pictures) { ['hare'] }

      it('asks for less') { expect(reason).to match(/only what you need/) }
    end

    context 'with a file that is no picture' do
      let(:picture) { false }

      it('asks for less') { expect(reason).to match(/only what you need/) }
    end
  end

  context 'with a Bash of a picture' do
    let(:tool) { 'Bash' }
    let(:input) { { 'command' => 'cat x.png' } }

    before { stub(desk).pictures { ['reed'] } }

    it('sends the minion') { expect(reason).to eq 'send the minion' }
  end

  context 'with an Agent' do
    let(:tool) { 'Agent' }
    let(:definitions) { Object.new }
    let(:text) { "---\nmodel: haiku\n---\n" }
    let(:input) { { 'subagent_type' => 'scout' } }

    before do
      data['cwd'] = '/work'
      stub(desk).definitions('/work') { definitions }
      mock(definitions).text('scout') { text }
    end

    it('is silent with a file on haiku') { expect(reason).to be_nil }

    context 'with no file' do
      let(:text) { '' }

      it('asks for haiku') { expect(reason).to match(/with model haiku/) }
    end
  end

  context 'with a JSON array' do
    it('raises TypeError') do
      expect { described_class.new(desk).reason([]) }.to raise_error(TypeError)
    end
  end

  context 'when it is a minion' do
    let(:row) { '{"timestamp":"2020-01-01T00:00:00Z"}' }
    let(:log) { [row] }

    let(:limit) { 5 }

    before do
      data.merge!('agent_id' => 'a1', 'transcript_path' => '/t.jsonl')
      stub(desk).log('/t.jsonl', 'a1') { log }
      stub(desk).limit('reed') { limit }
    end

    it('stops an old one') { expect(reason).to match(/\Atime is up: stop now/) }

    context 'with a limit of 1 minute' do
      let(:limit) { 1 }
      let(:row) { %({"timestamp":"#{(Time.now - 120).iso8601}"}) }

      it('stops a minion past it') { expect(reason).to match(/\Atime is up/) }
    end

    context 'with a limit of 10 minutes' do
      let(:limit) { 10 }
      let(:row) { %({"timestamp":"#{(Time.now - 120).iso8601}"}) }

      it('is silent within it') { expect(reason).to be_nil }
    end

    context 'with SendMessage' do
      let(:tool) { 'SendMessage' }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with StructuredOutput' do
      let(:tool) { 'StructuredOutput' }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'when no dude has the session' do
      let(:name) { nil }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'when it is new' do
      let(:row) { %({"timestamp":"#{Time.now.iso8601}"}) }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with no log' do
      let(:log) { [] }

      it('is silent') { expect(reason).to be_nil }
    end
  end
end
