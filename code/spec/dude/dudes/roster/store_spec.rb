require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/store'

describe Dude::Dudes::Roster::Store do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fig/roster.json' }
  let(:temp) { "#{path}.tmp.#{$$}" }
  let(:data) { { 'dudes' => { 'oak⑂🦦' => {} }, 'doms' => {} } }
  let(:text) { <<~JSON.chomp }
    {
      "silos": {
        "oak⑂🦦": {}
      },
      "doms": {}
    }
  JSON

  describe '#read' do
    before { stub(File).read { |*call| ascii(*call) } }

    def ascii(_path, options = {})
      text.dup.force_encoding(options.fetch(:encoding, 'US-ASCII'))
    end

    it('reads UTF-8 in a C locale') { expect(sut.read).to eq(data) }
  end

  describe '#read with no file' do
    let(:data) { { 'doms' => {}, 'dudes' => {} } }

    before { stub(File).read { raise Errno::ENOENT } }

    it('gives two empty groups') { expect(sut.read).to eq(data) }
  end

  describe '#read with a file that cannot be read' do
    before { stub(File).read { raise Errno::EACCES } }

    it('raises') { expect { sut.read }.to raise_error(Errno::EACCES) }
  end

  describe '#read with the dudes key' do
    let(:text) { '{"dudes": {"oak⑂🦦": {}}, "doms": {}}' }

    before { stub(File).read { text } }

    it('reads the rows as dudes') { expect(sut.read).to eq(data) }
  end

  describe '#read then save' do
    let(:saved) { <<~JSON.chomp }
      {
        "dudes": {
          "oak⑂🦦": {}
        },
        "doms": {}
      }
    JSON

    before do
      stub(File).read { text }
      stub(FileUtils).mkdir_p
      stub(File).rename
      mock(File).write(temp, saved)
    end

    it('saves an old key roster as dudes') { sut.save(sut.read) }
  end

  describe '#save' do
    let(:text) { <<~JSON.chomp }
      {
        "dudes": {
          "oak⑂🦦": {}
        },
        "doms": {}
      }
    JSON

    before do
      mock(FileUtils).mkdir_p('/fig').ordered
      mock(File).write(temp, text).ordered
      mock(File).rename(temp, path).ordered
    end

    it('writes a temp file, then renames it') { sut.save(data) }
  end

  describe '#discard' do
    before { stub(Dir).mktmpdir { '/plum' } }

    after { sut.discard }

    it('moves the file away') { mock(FileUtils).mv(path, '/plum') }
  end
end
