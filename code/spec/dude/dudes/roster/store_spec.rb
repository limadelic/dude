require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/store'

describe Dude::Dudes::Roster::Store do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fig/roster.json' }
  let(:temp) { '/fig/roster.json.tmp' }
  let(:data) { { 'silos' => { 'oak⑂🦦' => {} }, 'doms' => {} } }
  let(:text) { JSON.pretty_generate(data) }
  let(:steps) { [] }

  describe '#read' do
    before { stub(File).read { |*call| ascii(*call) } }

    def ascii(_path, options = {})
      text.dup.force_encoding(options.fetch(:encoding, 'US-ASCII'))
    end

    it('reads UTF-8 in a C locale') { expect(sut.read).to eq(data) }

    context 'when there is no file' do
      let(:data) { { 'doms' => {}, 'silos' => {} } }

      before { stub(File).read { raise Errno::ENOENT } }

      it('gives two empty groups') { expect(sut.read).to eq(data) }
    end
  end

  describe '#save' do
    let(:saving) do
      [[:folder, '/fig'], [:write, temp, text], [:rename, temp, path]]
    end

    before do
      stub(FileUtils).mkdir_p { |dir| steps << [:folder, dir] }
      stub(File).write { |*call| steps << [:write, *call] }
      stub(File).rename { |*call| steps << [:rename, *call] }
      sut.save(data)
    end

    it 'makes the folder, writes a temp file, then renames it' do
      expect(steps).to eq(saving)
    end

    it 'keeps a ⑂ name and an emoji as they are' do
      expect(steps[1].last).to include('"oak⑂🦦": {')
    end
  end

  describe '#discard' do
    before do
      stub(Dir).mktmpdir { '/plum' }
      stub(FileUtils).mv { |*call| steps << call }
      sut.discard
    end

    it('moves the file away') { expect(steps).to eq([[path, '/plum']]) }
  end
end
