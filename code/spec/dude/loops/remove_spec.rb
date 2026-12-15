require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/remove'

describe Dude::Loops::Remove do
  include RR::DSL

  let(:home) { '/fixture/home' }
  let(:sessions) { "#{home}/.claude/sessions" }
  let(:files) do
    {
      "#{sessions}/101.json" => session('one', '/tmp/one.sock'),
      "#{sessions}/103.json" => session('three', '/tmp/three.sock')
    }
  end
  let(:sockets) { ['/tmp/one.sock', '/tmp/three.sock'] }
  let(:sent) { [] }
  let(:rows) do
    [
      ['nag', 'Every 10 minutes', 'ping', '146042a8', 'one'],
      ['silo', 'At 07 minutes past the hour', 'beat', 'c7e638ea', 'two'],
      ['sancho', 'Every hour', 'check', 'd3d3d3d3', 'three']
    ]
  end
  let(:sut) { described_class.new(rows) }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| matching(pattern) }
    stub(File).read { |path| files.fetch(path) }
    stub(File).exist? { |path| sockets.include?(path) }
    stub(sut).deliver { |socket, text| sent << [socket, text] }
  end

  def matching(pattern)
    files.keys.select { |path| File.fnmatch(pattern, path) }
  end

  def session(id, socket)
    JSON.generate('sessionId' => id, 'messagingSocketPath' => socket)
  end

  def message(id)
    "dude loops rm: run CronDelete with id #{id}. Answer only '.'"
  end

  describe 'rm 1 3' do
    let(:sends) do
      [
        ['/tmp/one.sock', message('146042a8')],
        ['/tmp/three.sock', message('d3d3d3d3')]
      ]
    end

    it 'sends a CronDelete to each row session and prints each row' do
      lines = ['sent 1  nag  ping', 'sent 3  sancho  check']
      expect(sut.call([1, 3])).to eq(lines)
      expect(sent).to eq(sends)
    end
  end

  describe 'rm 1 9' do
    it 'sends nothing and names the unknown row' do
      error = 'loops error: no loop 9'
      expect { sut.call([1, 9]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end

  describe 'the delivery seam' do
    it 'is not wired yet' do
      seam = described_class.new(rows)
      expect { seam.send(:deliver, '/tmp/one.sock', 'hi') }
        .to raise_error(NotImplementedError)
    end
  end

  describe 'rm 2 with no session file' do
    it 'sends nothing and names the row with no socket' do
      error = 'loops error: no socket for 2'
      expect { sut.call([2]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end
end
