require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/block'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Block do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @tmp = File.realpath(dir)
      example.run
    end
  end

  let(:tmp) { @tmp }
  let(:claude) { "#{tmp}/.claude" }
  let(:cwd) { "#{tmp}/dev" }
  let(:own) { "#{cwd}/CLAUDE.local.md" }
  let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }
  let(:sut) { described_class.new(input, claude) }

  before { allow(Dir).to receive(:home).and_return(tmp) }

  def write(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def session(name)
    FileUtils.mkdir_p(cwd)
    write(
      "#{claude}/sessions/1.json",
      JSON.generate('sessionId' => 'sid', 'name' => name)
    )
  end

  describe '#path' do
    before do
      session('silo')
      write(own, "rules\n")
    end

    it 'is the own local' do
      expect(sut.path).to eq(own)
    end
  end

  describe '#header' do
    before { session('silo') }

    context 'when the own local exists' do
      before { write(own, "rules\n") }

      it 'gives the path line' do
        expect(sut.header).to eq("Your local: #{own}.")
      end
    end

    context 'when the New section has text' do
      before do
        write(own, "rules\n## New\n\n- sale at nune\n")
      end

      it 'adds the merge sentence to the line' do
        expect(sut.header).to eq(
          "Your local: #{own}. Merge its New section into Todo and Rules, " \
          "then remove the New section and its heading."
        )
      end
    end

    context 'when the New section is empty' do
      before { write(own, "rules\n## New\n\n") }

      it 'gives the path line only' do
        expect(sut.header).to eq("Your local: #{own}.")
      end
    end

    context 'when the own local is missing' do
      before { session('pimp') }

      it 'asks the dude to add its row' do
        expect(sut.header).to eq(
          'No local for pimp: ask dude to add your row.'
        )
      end
    end
  end

  describe '#writable?' do
    before { session('silo') }

    it 'is not true when the own local is missing' do
      expect(sut.writable?).to be_falsey
    end

    context 'when the own local exists' do
      before { write(own, "rules\n") }

      it 'is true' do
        expect(sut.writable?).to be(true)
      end
    end
  end
end
