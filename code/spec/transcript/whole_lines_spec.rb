require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/whole_lines'
require 'tmpdir'

describe Dude::Transcript::WholeLines do
  let(:reader) { Class.new { include Dude::Transcript::WholeLines }.new }
  let(:path) { File.join(Dir.mktmpdir('lines'), 'log.jsonl') }

  it 'yields a whole line that the log gained during the read' do
    File.write(path, "one\ntwo")
    got = []
    reader.each_whole_line(path, 0, 7) do |line|
      got << line
      File.write(path, "\n", mode: 'a') if got.size == 1
    end

    expect(got).to eq(["one\n", "two\n"])
  end

  context 'with three lines' do
    before { File.write(path, "one\ntwo\nthree\n") }

    def read(stop) = [].tap { |got| reader.each_whole_line(path, 0, stop) { got << _1 } }

    it('stops at the stop byte') { expect(read(8)).to eq(["one\n", "two\n"]) }
    it('stops before a line past the stop byte') { expect(read(5)).to eq(["one\n", "two\n"]) }
  end
end
