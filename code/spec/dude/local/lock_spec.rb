require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/line'
require_relative '../../../lib/dude/local/lock'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Lock do
  around do |example|
    Dir.mktmpdir do |dir|
      @tmp = File.realpath(dir)
      example.run
    end
  end

  let(:tmp) { @tmp }
  let(:path) { "#{tmp}/session.clean.lock" }
  let(:held) { Queue.new }
  let(:release) { Queue.new }

  it 'holds a second caller of the same path until the first is done' do
    first = Thread.new do
      described_class.new(path).call do
        held.push(:held)
        release.pop
      end
    end
    held.pop
    second = Thread.new { described_class.new(path).call { :second } }
    expect(second.join(0.5)).to be_nil
    release.push(:go)
    first.join
    expect(second.value).to eq(:second)
  end

  it 'makes the folder of the path when it is not there' do
    nested = "#{tmp}/new/session.clean.lock"
    expect(described_class.new(nested).call { :made }).to eq(:made)
    expect(File.exist?(nested)).to be(true)
  end

  it 'does not hold a caller of another path' do
    first = Thread.new do
      described_class.new(path).call do
        held.push(:held)
        release.pop
      end
    end
    held.pop
    other = Thread.new do
      described_class.new("#{tmp}/other.clean.lock").call { :other }
    end
    expect(other.join(5)).not_to be_nil
    release.push(:go)
    first.join
  end

  describe 'two recap runs of one session' do
    let(:cwd) { "#{tmp}/dev" }
    let(:claude) { "#{tmp}/.claude" }
    let(:own) { "#{cwd}/CLAUDE.local.md" }
    let(:transcript) { "#{tmp}/session.jsonl" }
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd,
        'hook_event_name' => 'PreCompact', 'transcript_path' => transcript
      }
    end
    let(:word) do
      {
        'type' => 'user', 'timestamp' => '2030-01-06T09:00:00.000Z',
        'origin' => { 'kind' => 'human' }, 'promptSource' => 'typed',
        'uuid' => 'typed-uuid',
        'message' => { 'role' => 'user', 'content' => 'ship it' }
      }
    end

    before do
      allow(Dir).to receive(:home).and_return(tmp)
      allow(Dude::StatusLine::StatusFile).to receive(:load).and_return({})
      allow(Dude::StatusLine::StatusFile).to receive(:save)
      FileUtils.mkdir_p(cwd)
      FileUtils.mkdir_p("#{claude}/sessions")
      File.write(
        "#{claude}/sessions/1.json",
        JSON.generate('sessionId' => 'sid', 'name' => 'silo')
      )
      File.write(own, "rules\n")
      File.write(transcript, "#{JSON.generate(word)}\n")
    end

    def line
      block = Dude::Local::Block.new(input, claude)
      Dude::Local::Line.new(input, block).call
    end

    it 'writes the new words one time' do
      allow_any_instance_of(Dude::Local::Marker).to receive(:time)
        .and_wrap_original do |original|
          time = original.call
          if Thread.current[:hold]
            held.push(:held)
            release.pop
          end
          time
        end
      first = Thread.new do
        Thread.current[:hold] = true
        line
      end
      held.pop
      second = Thread.new { line }
      expect(second.join(0.5)).to be_nil
      release.push(:go)
      first.join
      second.join
      expect(File.read(own).scan('- ship it').size).to eq(1)
    end
  end
end
