require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/bar_snapshot'

describe Dude::StatusLine::BarSnapshot, '.save' do
  include RR::DSL

  let(:files) { Object.new }
  let(:file) { Object.new }
  let(:session) { { 'session_id' => 'abc-123' } }
  let(:models) { { 'counts' => { 'opus' => 2 } } }
  let(:args) { [session, '{"a":1}', 180_000, { 'turns' => 2 }, '/bars'] }
  let(:save) { described_class.save(*args, files:) }
  let(:save_models) { described_class.save(*args, models:, files:) }
  let(:snapshot) do
    {
      'input' => '{"a":1}', 'window' => 180_000,
      'log' => { 'turns' => 2 }, 'models' => {}
    }
  end

  context 'with a session id' do
    before { stub(files).new('/bars/abc-123.json') { file } }

    context 'when it is saved' do
      before { mock(file).write(snapshot) }

      it('writes the snapshot under the session id') { save }
    end

    context 'when models are given' do
      before { mock(file).write(snapshot.merge('models' => models)) }

      it('writes the models state under its own key') { save_models }
    end

    context 'when the write fails' do
      let(:saved) { save }

      before { stub(file).write { raise Errno::ENOTDIR } }

      it('returns nil') { expect(saved).to be_nil }
    end
  end

  context 'with a session id that has a dot' do
    let(:session) { { 'session_id' => '../x' } }

    before { dont_allow(files).new }

    it('writes nothing') { save }
  end

  context 'with a session id that is no string' do
    let(:session) { { 'session_id' => 7 } }

    before { dont_allow(files).new }

    it('writes nothing') { save }
  end

  context 'without a session' do
    let(:session) { nil }

    before { dont_allow(files).new }

    it('writes nothing') { save }
  end

  context 'with no files given' do
    before do
      mock(Dude::JsonFile).new('/bars/abc-123.json') { file }
      mock(file).write(snapshot)
    end

    it('writes through JsonFile') { described_class.save(*args) }
  end
end

describe Dude::StatusLine::BarSnapshot, '.read' do
  include RR::DSL

  let(:files) { Object.new }
  let(:file) { Object.new }
  let(:read) { described_class.read('abc-123', '/bars', files:) }

  context 'with a saved session' do
    before { stub(files).new('/bars/abc-123.json') { file } }

    context 'when the file has the snapshot' do
      let(:data) { { 'input' => '{}' } }

      before { stub(file).read { data } }

      it('reads the saved snapshot') { expect(read).to eq(data) }
    end

    context 'when the file is not there' do
      before { stub(file).read { nil } }

      it('reads nothing') { expect(read).to be_nil }
    end

    context 'when the file is broken' do
      before { stub(file).read { raise JSON::ParserError } }

      it('reads nothing') { expect(read).to be_nil }
    end

    context 'when the file cannot be read' do
      before { stub(file).read { raise Errno::EACCES } }

      it('reads nothing') { expect(read).to be_nil }
    end
  end

  context 'with no files given' do
    before do
      mock(Dude::JsonFile).new('/bars/abc-123.json') { file }
      stub(file).read { { 'input' => '{}' } }
    end

    let(:read) { described_class.read('abc-123', '/bars') }

    it('reads through JsonFile') { expect(read).to eq('input' => '{}') }
  end

  context 'with an invalid id' do
    let(:read) { described_class.read('../x', '/bars', files:) }

    before { dont_allow(files).new }

    it('reads nothing') { expect(read).to be_nil }
  end
end
