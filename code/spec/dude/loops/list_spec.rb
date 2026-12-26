require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/list'

describe Dude::Loops::List do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:agents) { Object.new }
  let(:home) { '/fixture/home' }
  let(:jobs) { "#{home}/.claude/jobs" }
  let(:projects) { "#{home}/.claude/projects" }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:id) { '1f23195b' }
  let(:files) { {} }
  let(:all_rows) { [] }
  let(:live_rows) { [{ 'id' => id }] }
  let(:prompt) { 'read your local and respect the riley!!!' }
  let(:ten) { '*/10 * * * *' }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| matching(pattern) }
    stub(File).read { |path| files.fetch(path) { IO.read(path) } }
    stub(File).foreach { |path, &block| read_lines(path, &block) }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows { |*flags| flags == ['--all'] ? all_rows : live_rows }
    stub($stdout).tty? { false }
  end

  def matching(pattern)
    files.keys.select { |path| File.fnmatch(pattern, path) }
  end

  def read_lines(path, &block)
    files.fetch(path) { raise Errno::ENOENT, path }.each_line(&block)
  end

  def job(name: 'nag', kinds: ['session_cron'], parent: nil)
    state = {
      'sessionId' => session,
      'name' => name,
      'forkParentSessionId' => parent,
      'inFlight' => { 'kinds' => kinds }
    }
    files["#{jobs}/#{session}/state.json"] = JSON.generate(state)
  end

  def carry(*tasks)
    attachment = { 'type' => 'session_cron_carry', 'tasks' => tasks }
    files["#{jobs}/#{session}/parent-transcript.jsonl"] =
      JSON.generate('attachment' => attachment)
  end

  def task(id_task, cron, text = prompt)
    { 'id' => id_task, 'cron' => cron, 'prompt' => text, 'recurring' => true }
  end

  def transcript(*records)
    lines = records.map { |record| JSON.generate(record) }
    files["#{projects}/-proj/#{session}.jsonl"] = lines.join("\n")
  end

  def message(item)
    { 'message' => { 'content' => [item] } }
  end

  def tool_use(tool, name, input)
    { 'type' => 'tool_use', 'id' => tool, 'name' => name, 'input' => input }
  end

  def tool_result(tool, reply)
    { 'type' => 'tool_result', 'tool_use_id' => tool, 'content' => reply }
  end

  def create(id_task, cron, text = prompt)
    tool = "toolu_#{id_task}"
    input = { 'cron' => cron, 'prompt' => text, 'recurring' => true }
    reply = "Scheduled recurring job #{id_task} (#{cron}). Next run: soon."
    [
      message(tool_use(tool, 'CronCreate', input)),
      message(tool_result(tool, reply))
    ]
  end

  def own_carry(*tasks)
    { 'attachment' => { 'type' => 'session_cron_carry', 'tasks' => tasks } }
  end

  def delete(id_task)
    message(tool_use('toolu_del', 'CronDelete', { 'id' => id_task }))
  end

  def parent_append(record)
    path = "#{jobs}/#{session}/parent-transcript.jsonl"
    files[path] = "#{files[path]}\n#{JSON.generate(record)}"
  end

  def parent_delete(id_task)
    parent_append(delete(id_task))
  end

  describe 'picked rows' do
    let(:picked) { [['nag', 'Every 10 minutes', 'ping', '146042a8', session]] }

    it 'lists only the picked rows, numbered from 1' do
      expect(sut.call(picked)).to eq(['1  nag  Every 10 minutes  ping'])
    end
  end

  describe 'a prompt of many lines' do
    let(:picked) do
      [
        ['nag', 'Every 10 minutes', "\n  \nping\npong", '146042a8', session]
      ]
    end

    it 'lists only the first line with text' do
      expect(sut.call(picked)).to eq(['1  nag  Every 10 minutes  ping'])
    end
  end

  describe 'a pipe with no terminal' do
    let(:picked) do
      [['nag', 'Every 10 minutes', 'ping pong', '146042a8', session]]
    end

    before { stub($stdout).tty? { false } }

    it 'lists the whole first line' do
      expect(sut.call(picked)).to eq(['1  nag  Every 10 minutes  ping pong'])
    end
  end

  describe 'a terminal' do
    let(:picked) do
      [['nag', 'Every 10 minutes', 'ping pong', '146042a8', session]]
    end

    before do
      stub($stdout).tty? { true }
      stub(Thor::Shell::Terminal).terminal_width { 30 }
    end

    it 'cuts the line to the width of the terminal' do
      expect(sut.call(picked)).to eq(['1  nag  Every 10 minutes  ping'])
    end
  end

  describe 'a terminal with wide characters' do
    let(:picked) { [['nag', 'Every 10 minutes', prompt, '146042a8', session]] }

    before do
      stub($stdout).tty? { true }
      stub(Thor::Shell::Terminal).terminal_width { 30 }
    end

    context 'with a prompt of emojis' do
      let(:prompt) { '🐇' * 30 }

      it 'cuts it to the emojis that fit, two columns each' do
        expect(sut.call(picked)).to eq(["1  nag  Every 10 minutes  #{'🐇' * 2}"])
      end
    end

    context 'with a wide character that would be half out' do
      let(:prompt) { 'abc界' }

      it 'leaves the character out' do
        expect(sut.call(picked)).to eq(['1  nag  Every 10 minutes  abc'])
      end
    end

    context 'with a wide character that fits exactly' do
      let(:prompt) { 'ab界' }

      it 'keeps the character' do
        expect(sut.call(picked)).to eq(['1  nag  Every 10 minutes  ab界'])
      end
    end
  end

  {
    '4-59/10 * * * *' => 'Every 10 minutes',
    '9-59/10 * * * *' => 'Every 10 minutes',
    '0-30/10 * * * *' =>
      'Every 10 minutes, minutes 00 through 30 past the hour',
    '4-30/10 * * * *' =>
      'Every 10 minutes, minutes 04 through 30 past the hour',
    '30-59/10 * * * *' =>
      'Every 10 minutes, minutes 30 through 59 past the hour',
    '10-59/10 * * * *' =>
      'Every 10 minutes, minutes 10 through 59 past the hour',
    '4-59/10 9-17 * * *' => 'Every 10 minutes, between 9:00 AM and 5:59 PM',
    '4-59/10 * 1 * *' => 'Every 10 minutes, on day 1 of the month',
    '*/10 9-17 * * *' => 'Every 10 minutes, between 9:00 AM and 5:59 PM',
    '5 * * * *' => 'At 05 minutes past the hour',
    '4-59 * * * *' => 'Minutes 04 through 59 past the hour',
    '0 9 * * *' => 'At 9:00 AM',
    '0 9 * * 1' => 'At 9:00 AM, only on Monday'
  }.each do |cron, words|
    describe "a time of #{cron}" do
      before do
        job
        carry(task('146042a8', cron))
      end

      it "says #{words}" do
        expect(sut.call).to eq(["1  nag  #{words}  #{prompt}"])
      end
    end
  end

  describe 'carry only' do
    before do
      job
      carry(task('146042a8', ten))
    end

    it 'lists the carried cron with its period in words and its prompt' do
      expect(sut.call).to eq(["1  nag  Every 10 minutes  #{prompt}"])
    end
  end

  describe 'carry and create' do
    before do
      job
      carry(task('146042a8', ten))
      transcript(*create('b2b2b2b2', '*/15 * * * *', 'heartbeat'))
    end

    it 'lists the carried cron and the created one' do
      expect(sut.call).to eq(
        [
          "1  nag  Every 10 minutes  #{prompt}",
          '2  nag  Every 15 minutes  heartbeat'
        ]
      )
    end
  end

  describe 'a session that was cleared' do
    let(:cleared) { 'b057e923-1111-4222-8333-444455556666' }

    before do
      job
      transcript(*create('a1a1a1a1', ten, 'before the clear'))
      path = "#{jobs}/#{session}/state.json"
      state = JSON.parse(files[path]).merge('resumeSessionId' => cleared)
      files[path] = JSON.generate(state)
      files["#{projects}/-proj/#{cleared}.jsonl"] =
        create('b2b2b2b2', '*/15 * * * *', 'heartbeat')
          .map { |record| JSON.generate(record) }.join("\n")
    end

    it 'lists the loop of the session that runs now' do
      expect(sut.call).to eq(['1  nag  Every 15 minutes  heartbeat'])
    end
  end

  describe 'create and delete' do
    before do
      job
      records = create('b2b2b2b2', '*/15 * * * *', 'heartbeat')
      transcript(*records, delete('b2b2b2b2'))
    end

    it 'lists nothing once the created cron is deleted' do
      expect(sut.call).to eq([])
    end
  end

  describe 'own transcript carry drops a create it does not carry' do
    before do
      job
      transcript(
        *create('73671adc', '7 * * * *', 'heartbeat'),
        own_carry(task('fd4f24f2', ten, 'stay'))
      )
    end

    it 'lists only the carried cron' do
      expect(sut.call).to eq(["1  nag  Every 10 minutes  stay"])
    end
  end

  describe 'quoted carry word in own transcript keeps the create' do
    before do
      job
      transcript(
        *create('b2b2b2b2', '*/15 * * * *', 'heartbeat'),
        message('type' => 'text', 'text' => 'grep session_cron_carry')
      )
    end

    it 'lists the created cron' do
      expect(sut.call).to eq(['1  nag  Every 15 minutes  heartbeat'])
    end
  end

  describe 'quoted carry word in parent transcript keeps the carry' do
    before do
      job
      carry(task('146042a8', ten))
      parent_append(
        message('type' => 'text', 'text' => 'grep session_cron_carry')
      )
    end

    it 'lists the carried cron' do
      expect(sut.call).to eq(["1  nag  Every 10 minutes  #{prompt}"])
    end
  end

  describe 'create after own transcript carry' do
    before do
      job
      transcript(
        *create('73671adc', '7 * * * *', 'heartbeat'),
        own_carry(task('fd4f24f2', ten, 'stay')),
        *create('b2b2b2b2', '*/15 * * * *', 'later')
      )
    end

    it 'lists the carried cron and the cron created after it' do
      expect(sut.call).to eq(
        [
          '1  nag  Every 15 minutes  later',
          '2  nag  Every 10 minutes  stay'
        ]
      )
    end
  end

  describe 'create and failed delete' do
    before do
      job
      records = create('c7e638ea', '7 * * * *', 'heartbeat')
      reply = "No scheduled job with id 'c7e638ea'"
      transcript(*records, delete('c7e638ea'), tool_result('toolu_del', reply))
    end

    it 'lists nothing once the delete is sent' do
      expect(sut.call).to eq([])
    end
  end

  describe 'duplicate carried crons' do
    before do
      job
      carry(task('146042a8', ten), task('fa5677c0', ten))
    end

    it 'lists the same cron and prompt once' do
      expect(sut.call).to eq(["1  nag  Every 10 minutes  #{prompt}"])
    end
  end

  describe 'carried cron deleted in the parent transcript' do
    before do
      job
      carry(task('146042a8', ten, 'gone'), task('fa5677c0', ten))
      parent_delete('146042a8')
    end

    it 'drops only the deleted carried cron' do
      expect(sut.call).to eq(["1  nag  Every 10 minutes  #{prompt}"])
    end
  end

  describe 'carried cron deleted in the parent session transcript' do
    let(:parent) { 'a938a3bf-b772-4249-a406-055e1fa1b83d' }

    before do
      job(parent: parent)
      carry(task('146042a8', ten, 'gone'), task('fa5677c0', ten))
      path = "#{projects}/-proj/#{parent}.jsonl"
      files[path] = JSON.generate(delete('146042a8'))
    end

    it 'drops the deleted carried cron' do
      expect(sut.call).to eq(["1  nag  Every 10 minutes  #{prompt}"])
    end
  end

  describe 'rows sorted by cron id' do
    before do
      job
      carry(task('fa5677c0', ten, 'later'))
      transcript(*create('0a0a0a0a', '*/15 * * * *', 'first'))
    end

    it 'numbers the rows by cron id, the same on every call' do
      expected = [
        '1  nag  Every 15 minutes  first',
        '2  nag  Every 10 minutes  later'
      ]
      expect(sut.call).to eq(expected)
      expect(sut.call).to eq(expected)
    end
  end

  describe 'no carry and no transcript' do
    before { job }

    it 'lists nothing' do
      expect(sut.call).to eq([])
    end
  end

  describe 'cron job with no name' do
    before do
      job(name: nil)
      all_rows << { 'id' => id, 'name' => 'plum' }
      carry(task('146042a8', ten))
    end

    it 'takes the name from claude agents --all' do
      expect(sut.call).to eq(["1  plum  Every 10 minutes  #{prompt}"])
    end
  end

  describe 'cron job that is not live' do
    let(:live_rows) { [] }

    before do
      job
      carry(task('146042a8', ten))
    end

    it 'lists nothing' do
      expect(sut.call).to eq([])
    end
  end

  describe 'job that is not a cron loop' do
    before do
      job(kinds: ['bash'])
      carry(task('146042a8', ten))
    end

    it 'skips it' do
      expect(sut.call).to eq([])
    end
  end

  describe 'jobs dir with no state.json' do
    before do
      files["#{jobs}/broken/parent-transcript.jsonl"] = ''
    end

    it 'skips it' do
      expect(sut.call).to eq([])
    end
  end

  describe '#names' do
    before do
      job
      carry(task('146042a8', ten))
    end

    it 'gives the name of each row' do
      expect(sut.names(nil)).to eq(['nag'])
    end
  end

  describe '#clear' do
    let(:remover) { Object.new }
    let(:picked) { [['nag', 'Every 10 minutes', 'ping', '146042a8', session]] }

    before { stub(Dude::Loops::Remove).new(picked) { remover } }

    context 'when every loop is removed' do
      before { stub(remover).call([1]) { [true] } }

      it 'returns true' do
        expect(sut.clear(picked, [1])).to be true
      end
    end

    context 'when a loop is not removed' do
      before { stub(remover).call([1]) { [false] } }

      it 'returns false' do
        expect(sut.clear(picked, [1])).to be false
      end
    end

    context 'when a loop number is not listed' do
      before do
        stub(remover).call([9]) do
          raise Dude::Loops::Remove::Error, 'no loop 9'
        end
      end

      it 'prints the error and returns false' do
        expect do
          expect(sut.clear(picked, [9])).to be false
        end.to output("no loop 9\n").to_stderr
      end
    end
  end
end
