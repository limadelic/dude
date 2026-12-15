require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/rulings'

describe Dude::Compact::Rulings do
  include RR::DSL

  let(:sut) { described_class.new(local) }
  let(:local) { '/zorb/CLAUDE.local.md' }
  let(:local_text) { 'Riley: ship the parser' }
  let(:row) { 'Nov 18 7:33 PM ship the parser on Monday' }
  let(:text) { 'Nov 18 7:33 PM ship the parser' }
  let(:fresh) { [['id-first', row]] }
  let(:learned) { { 'id-first' => { 'text' => text, 'ruling' => true } } }
  let(:ruling_line) { "- the human, Nov 18: \"ship the parser\"\n" }
  let(:heading) { "\n## Rulings\n" }
  let(:appended) { [] }

  before do
    stub(File).read(local) { local_text }
    stub(File).write(local, anything, mode: 'a') { |_, data| appended << data }
  end

  describe '#add' do
    it 'appends the ruling under a heading when the heading is missing' do
      sut.add(fresh, learned)
      expect(appended).to eq(["#{heading}#{ruling_line}"])
    end

    context 'when the ruling text starts with a colon stamp' do
      let(:text) { 'Nov 18 7:33 PM: ship the parser' }

      it 'appends the ruling without the stamp' do
        sut.add(fresh, learned)
        expect(appended).to eq(["#{heading}#{ruling_line}"])
      end
    end

    context 'when the heading is there' do
      let(:local_text) { "Riley: ship the parser\n## Rulings\n" }

      it 'appends the ruling only' do
        sut.add(fresh, learned)
        expect(appended).to eq([ruling_line])
      end
    end

    context 'when the local is missing' do
      before do
        stub(File).read(local) { raise Errno::ENOENT }
      end

      it 'appends the heading and the ruling' do
        sut.add(fresh, learned)
        expect(appended).to eq(["#{heading}#{ruling_line}"])
      end
    end

    context 'when no ask is a ruling' do
      let(:learned) { { 'id-first' => { 'text' => text, 'ruling' => false } } }

      it 'appends nothing' do
        sut.add(fresh, learned)
        expect(appended).to be_empty
      end
    end

    context 'when there is no local' do
      let(:local) { nil }

      it 'appends nothing' do
        sut.add(fresh, learned)
        expect(appended).to be_empty
      end
    end
  end
end
