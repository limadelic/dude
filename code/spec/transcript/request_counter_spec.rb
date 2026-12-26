require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/request_counter'
require 'fileutils'
require 'tmpdir'

describe Dude::Transcript::RequestCounter do
  include RR::DSL

  let(:dir) { Dir.mktmpdir('requests') }
  let(:path) { File.join(dir, 'session.jsonl') }
  let(:sub_dir) { File.join(dir, 'session', 'subagents') }
  let(:sut) { described_class.new }

  def request(model, id)
    "#{JSON.generate(message: { model: model, id: id })}\n"
  end

  def opus(id) = request('claude-opus-5', id)

  def write_log(*lines) = File.write(path, lines.join)

  def append_log(*lines) = File.write(path, lines.join, mode: 'a')

  def write_agent(name, *lines)
    FileUtils.mkdir_p(sub_dir)
    File.write(File.join(sub_dir, name), lines.join)
  end

  def counts_of(state) = state['counts']

  def offset_of(state) = state['files'][path]['offset']

  it 'counts every request of a new log' do
    write_log(opus('msg-1'), request('claude-haiku-4-5-20251001', 'msg-2'))

    expect(counts_of(sut.advance(path, {}))).to eq('opus' => 1, 'haiku' => 1)
  end

  it 'counts the four model families' do
    write_log(
      opus('msg-1'), request('claude-sonnet-5', 'msg-2'),
      request('claude-fable-5', 'msg-3'), request('claude-haiku-4-5', 'msg-4')
    )

    expect(counts_of(sut.advance(path, {})))
      .to eq(
        'opus' => 1, 'sonnet' => 1, 'fable' => 1, 'haiku' => 1
      )
  end

  it 'saves the offset after the last whole line' do
    write_log(opus('msg-1'))

    expect(offset_of(sut.advance(path, {}))).to eq(File.size(path))
  end

  it 'counts only the lines after the saved offset' do
    write_log(opus('msg-1'))
    state = sut.advance(path, {})
    append_log(request('claude-sonnet-5', 'msg-2'))

    expect(counts_of(sut.advance(path, state)))
      .to eq(
        'opus' => 1, 'sonnet' => 1
      )
  end

  it 'does not read the bytes before the saved offset again' do
    write_log(opus('msg-1'))
    state = sut.advance(path, {})
    size = File.size(path)
    File.binwrite(path, "#{'x' * (size - 1)}\n")

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1)
  end

  it 'counts a half last line only when it is whole' do
    second = request('claude-haiku-4-5', 'msg-2')
    write_log(opus('msg-1'), second[0...10])
    state = sut.advance(path, {})

    expect(counts_of(state)).to eq('opus' => 1)

    append_log(second[10..])

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1, 'haiku' => 1)
  end

  it 'does not count a message id twice when a later line repeats it' do
    write_log(opus('msg-1'))
    state = sut.advance(path, {})
    append_log(opus('msg-1'), opus('msg-1'))

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1)
  end

  it 'remembers the last 16 message ids of a log' do
    write_log(*(1..17).map { opus("msg-#{_1}") })
    state = sut.advance(path, {})
    append_log(opus('msg-17'))

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 17)
  end

  it 'counts from the start when the log is shorter than the saved offset' do
    write_log(opus('msg-1'), opus('msg-2'))
    state = sut.advance(path, {})
    write_log(request('claude-haiku-4-5', 'msg-3'))

    expect(counts_of(sut.advance(path, state))).to eq('haiku' => 1)
  end

  it 'counts from the start when the saved state is broken' do
    write_log(opus('msg-1'))
    bad = { 'offset' => 'x', 'ids' => 'no', 'counts' => [] }
    state = { 'files' => { path => bad } }

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1)
  end

  it 'counts from the start when the saved state is not a hash' do
    write_log(opus('msg-1'))

    expect(counts_of(sut.advance(path, 'broken'))).to eq('opus' => 1)
  end

  it 'skips lines that are not a request' do
    write_log(
      "not json\n", "[1]\n", "\"text\"\n", "{\"message\":\"x\"}\n",
      "{\"message\":{\"id\":\"msg-0\"}}\n",
      "{\"message\":{\"model\":\"claude-opus-5\"}}\n", opus('msg-1')
    )

    expect(counts_of(sut.advance(path, {}))).to eq('opus' => 1)
  end

  it 'counts nothing for a missing log' do
    expect(sut.advance(File.join(dir, 'none.jsonl'), {}))
      .to eq(
        'files' => {}, 'counts' => {}
      )
  end

  it 'counts nothing without a log path' do
    expect(counts_of(sut.advance(nil, {}))).to eq({})
  end

  it 'counts the subagent logs from their start' do
    write_log(opus('msg-1'))
    state = sut.advance(path, {})
    write_agent('agent-1.jsonl', request('claude-haiku-4-5', 'msg-2'))

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1, 'haiku' => 1)
  end

  it 'counts only the new lines of a subagent log' do
    write_log(opus('msg-1'))
    write_agent('agent-1.jsonl', request('claude-haiku-4-5', 'msg-2'))
    state = sut.advance(path, {})
    agent = File.join(sub_dir, 'agent-1.jsonl')
    File.write(agent, request('claude-haiku-4-5', 'msg-3'), mode: 'a')

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1, 'haiku' => 2)
  end

  it 'drops the counts of a subagent log that is gone' do
    write_log(opus('msg-1'))
    write_agent('agent-1.jsonl', request('claude-haiku-4-5', 'msg-2'))
    state = sut.advance(path, {})
    File.delete(File.join(sub_dir, 'agent-1.jsonl'))

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 1)
  end

  it 'counts the same message id in two files' do
    write_log(opus('msg-1'))
    write_agent('agent-1.jsonl', opus('msg-1'))

    expect(counts_of(sut.advance(path, {}))).to eq('opus' => 2)
  end

  it 'keeps the order of the families as they first appear' do
    write_log(request('claude-haiku-4-5', 'msg-1'), opus('msg-2'))
    write_agent('agent-1.jsonl', request('claude-sonnet-5', 'msg-3'))

    expect(counts_of(sut.advance(path, {})).keys).to eq(%w[haiku opus sonnet])
  end

  it 'counts a request line with an invalid UTF-8 byte in its text' do
    text = "a\xffb".b
    head = '{"message":{"model":"claude-opus-5","id":"bad","text":"'
    bad = "#{head}#{text}\"}}\n".b
    write_log(bad, request('claude-haiku-4-5', 'msg-2'))

    expect(counts_of(sut.advance(path, {}))).to eq('opus' => 1, 'haiku' => 1)
  end

  it 'parses only the lines that hold a model and an id' do
    write_log("{\"message\":{\"id\":\"msg-0\"}}\n", opus('msg-1'))
    mock.proxy(sut).parse_line(anything).times(1)

    sut.advance(path, {})
  end

  it 'counts an id that comes back within 16 others once' do
    write_log(opus('msg-0'), *(1..15).map { opus("msg-#{_1}") })
    state = sut.advance(path, {})
    append_log(opus('msg-0'))

    expect(counts_of(sut.advance(path, state))).to eq('opus' => 16)
  end

  it 'reads no more than its budget of new bytes in one draw' do
    write_log(*(1..10).map { opus("msg-#{_1}") })
    budget = opus('msg-1').bytesize * 3

    expect(counts_of(described_class.new(budget).advance(path, {})))
      .to eq(
        'opus' => 3
      )
  end

  it 'reads a line longer than the budget whole' do
    write_log(opus('msg-1'), opus('msg-2'))

    expect(counts_of(described_class.new(5).advance(path, {})))
      .to eq(
        'opus' => 1
      )
  end

  it 'gives the same counts after small draws as one full read' do
    write_log(*(1..10).map { opus("msg-#{_1}") })
    haiku = (1..4).map { request('claude-haiku-4-5', "a-#{_1}") }
    write_agent('agent-1.jsonl', *haiku)
    full = counts_of(sut.advance(path, {}))
    small = described_class.new(100)
    first = small.advance(path, {})
    state = first
    20.times { state = small.advance(path, state) }

    expect(counts_of(first)).not_to eq(full)
    expect(counts_of(state)).to eq(full)
  end

  it 'keeps the saved state of a file that gets no bytes in a draw' do
    write_log(opus('msg-1'))
    write_agent('agent-1.jsonl', request('claude-haiku-4-5', 'msg-2'))
    state = sut.advance(path, {})
    agent = File.join(sub_dir, 'agent-1.jsonl')
    saved = state['files'][agent]
    append_log(opus('msg-3'))
    budget = opus('msg-3').bytesize

    after = described_class.new(budget).advance(path, state)

    expect(after['files'][agent]).to eq(saved)
  end

  it 'shares the budget between the files of a draw' do
    write_log(*(1..3).map { opus("msg-#{_1}") })
    write_agent('agent-1.jsonl', request('claude-haiku-4-5', 'msg-4'))
    agent = File.join(sub_dir, 'agent-1.jsonl')
    state = described_class.new(opus('msg-1').bytesize * 3).advance(path, {})

    expect(counts_of(state)).to eq('opus' => 3)
    expect(state['files'][agent]['offset']).to eq(0)
  end
end
