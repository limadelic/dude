require 'fileutils'
require 'json'
require 'dude/guide/on_dude'
require 'dude/helpers/switch_command'

RSpec.describe Dude::Guide::OnDude do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:data) do
    silos = {
      'walter' => { 'id' => 'w', 'home' => home },
      'dude' => { 'id' => 'd', 'home' => home }
    }
    { 'doms' => {}, 'silos' => silos }
  end
  let(:parked) { File.join(home, 'off.json') }
  let(:row) { nil }
  let(:job) { nil }
  let(:job_session) { 'w' }
  let(:transcript) { nil }
  let(:settings) { {} }
  let(:live) { false }

  before do
    File.write(roster, JSON.dump(data))
    File.write(parked, JSON.dump('walter' => row)) if row
    FileUtils.mkdir_p(File.join(home, '.claude'))
    File.write(
      File.join(home, '.claude', 'settings.json'),
      JSON.dump(settings)
    ) if settings
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow(Dude::Dudes::Parked).to receive(:new).and_return(
      Dude::Dudes::Parked.new(parked)
    )
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) {
      live ? [{ 'id' => 'l', 'name' => 'walter', 'sessionId' => 'x' }] : []
    }
    write_job if job
    allow(Dude::Dudes::ResumeFlags).to receive(:file_mode) { transcript }
  end

  def write_job
    dir = File.join(home, '.claude', 'jobs', 'a1b2c3d4')
    FileUtils.mkdir_p(dir)
    state = { 'sessionId' => job_session, 'respawnFlags' => job }
    File.write(File.join(dir, 'state.json'), JSON.dump(state))
  end

  def question(line) = described_class.new(line.split(' ', -1)).question

  def prompts(name) = "This starts #{name} with permission prompts on: " \
    'it asks you before it makes a change that you did not allow yet. y/n'

  def free(name) = "This starts #{name} with no permission prompts: it " \
    'changes files and runs commands without asking you. y/n'

  def mode(name,
    word) = "This starts #{name} in the permission mode #{word}. y/n"

  def snapshot
    Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).sort.map do |path|
      [path, File.file?(path) ? File.read(path) : nil]
    end
  end

  context 'with a stopped job that has its own flags' do
    let(:job) { %w[--permission-mode acceptEdits] }

    before do
      stopped = {
        'id' => 'j', 'name' => 'walter', 'sessionId' => 'w',
        'state' => 'stopped'
      }
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) do |_, *a|
        a.empty? ? [] : [stopped]
      end
    end

    it 'names the mode of the job' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with folder settings that name a mode' do
    let(:folder) { File.join(home, 'walter') }
    let(:data) do
      {
        'doms' => {},
        'silos' => { 'walter' => { 'id' => 'w', 'home' => folder } }
      }
    end

    before do
      FileUtils.mkdir_p(File.join(folder, '.claude'))
      File.write(
        File.join(folder, '.claude', 'settings.json'),
        JSON.dump('permissions' => { 'defaultMode' => 'acceptEdits' })
      )
    end

    it 'names the mode the folder settings name' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with a roster row and no session' do
    let(:data) { { 'doms' => {}, 'silos' => { 'walter' => {} } } }

    it 'fails with no session and asks nothing' do
      expect { question('on walter') }.to raise_error(
        Dude::Guide::Failed, "failed: no session: walter\n"
      )
    end
  end

  context 'with a parked row that saved a mode' do
    let(:row) {
      { 'id' => 'd', 'cwd' => home, 'flags' => %w[--permission-mode default] }
    }

    it 'says prompts on for default' do
      expect(question('on walter')).to eq prompts('walter')
    end
  end

  context 'with a parked row that saved acceptEdits' do
    let(:row) {
      {
        'id' => 'd', 'cwd' => home,
        'flags' => %w[--permission-mode acceptEdits]
      }
    }

    it 'names the mode' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with a parked row that saved bypassPermissions' do
    let(:row) {
      {
        'id' => 'd', 'cwd' => home,
        'flags' => %w[--permission-mode bypassPermissions]
      }
    }

    it 'says no prompts' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with a parked row that saved bypassPermissions as one word' do
    let(:row) {
      {
        'id' => 'd', 'cwd' => home,
        'flags' => %w[--permission-mode=bypassPermissions]
      }
    }

    it 'says no prompts and the real start gets the same flag' do
      expect(question('on walter')).to eq free('walter')
      allow(Dude::Dudes::TranscriptFile).to receive(:new)
        .and_return(double(exist?: true))
      expect(Dude::Dudes::JobId).to receive(:launch).with(
        '--bg', '--name', 'walter', '--resume', 'd',
        '--permission-mode=bypassPermissions', chdir: home
      ).and_return('1a2b3c4d')
      Dude::Dudes::Unpark.new(
        'walter', Dude::Dudes::Parked.new(parked), nil
      ).call
    end
  end

  context 'with a settings file that is an array' do
    let(:settings) { [] }

    it 'says the mode is not known' do
      expect(question('on walter')).to eq(
        'This starts walter. dude does not know its permission mode and ' \
        'passes none: Claude starts with its own settings. y/n'
      )
    end
  end

  context 'with a settings file that is a string' do
    let(:settings) { 'not json' }

    it 'says the mode is not known' do
      expect(question('on walter')).to eq(
        'This starts walter. dude does not know its permission mode and ' \
        'passes none: Claude starts with its own settings. y/n'
      )
    end
  end

  context 'with an unreadable settings file and a saved mode flag' do
    let(:settings) { 'not json' }
    let(:row) {
      { 'id' => 'd', 'cwd' => home, 'flags' => %w[--permission-mode=plan] }
    }

    it 'names the mode and not the unknown one' do
      expect(question('on walter')).to eq(
        'This starts walter in the permission mode plan. y/n'
      )
    end
  end

  context 'with a parked row that saved the skip flag' do
    let(:row) {
      {
        'id' => 'd', 'cwd' => home,
        'flags' => %w[--dangerously-skip-permissions]
      }
    }

    it 'says no prompts' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with a parked row that saved an empty list' do
    let(:row) { { 'id' => 'd', 'cwd' => home, 'flags' => [] } }
    let(:settings) { { 'permissions' => { 'defaultMode' => 'acceptEdits' } } }

    it 'falls to the settings default' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with a parked row with an empty list and a job with the skip flag' do
    let(:row) { { 'id' => 'd', 'cwd' => home, 'flags' => [] } }
    let(:job) { %w[--dangerously-skip-permissions] }
    let(:settings) { { 'permissions' => { 'defaultMode' => 'acceptEdits' } } }

    it 'does not read the job and falls to the settings default' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with a job that has the skip flag' do
    let(:job) { %w[--dangerously-skip-permissions] }

    it 'says no prompts' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with a job that has an empty list' do
    let(:job) { [] }
    let(:settings) { { 'permissions' => { 'defaultMode' => 'acceptEdits' } } }

    it 'does not skip and falls to the settings default' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with no job and a transcript in bypassPermissions' do
    let(:transcript) { 'bypassPermissions' }

    it 'says no prompts' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with no job and a transcript in default' do
    let(:transcript) { 'default' }
    let(:settings) { { 'permissions' => { 'defaultMode' => 'acceptEdits' } } }

    it 'falls to the settings default' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with nothing saved and no settings default' do
    let(:settings) { {} }

    it 'says prompts on' do
      expect(question('on walter')).to eq prompts('walter')
    end
  end

  context 'with nothing saved and a bypassPermissions default' do
    let(:settings) {
      { 'permissions' => { 'defaultMode' => 'bypassPermissions' } }
    }

    it 'says no prompts' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with nothing saved and an acceptEdits default' do
    let(:settings) { { 'permissions' => { 'defaultMode' => 'acceptEdits' } } }

    it 'names the mode' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  context 'with no settings file' do
    let(:settings) { nil }

    it 'says prompts on' do
      expect(question('on walter')).to eq prompts('walter')
    end
  end

  it 'asks for NAME on' do
    expect(question('walter on')).to eq prompts('walter')
  end

  it 'asks for the dude dude when bare on' do
    expect(question('on')).to eq prompts('dude')
  end

  context 'when the dude is on already' do
    let(:live) { true }

    it 'fails with the gem line and asks nothing' do
      expect { question('on walter') }.to raise_error(
        Dude::Guide::Failed, "walter is on already\n"
      )
    end
  end

  context 'when the job of the dude is stopped and has no pid' do
    before do
      stopped = { 'id' => 'j', 'name' => 'walter', 'sessionId' => 'w' }
      stopped['state'] = 'stopped'
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) do |_, *a|
        a.empty? ? [] : [stopped]
      end
    end

    it 'asks the question, not on already' do
      expect(question('on walter')).to eq prompts('walter')
    end
  end

  it 'fails with the gem line for no such dude' do
    expect { question('on ghost') }.to raise_error(
      Dude::Guide::Failed, "failed: no dude named ghost\n"
    )
  end

  [
    'on walter donny', 'on dom fig', 'on doms', 'on *', 'on walter on',
    'walter hello on', 'walter hello off'
  ]
    .each do |line|
    it "refuses #{line.inspect} with 422" do
      expect { question(line) }.to raise_error(Dude::Guide::Reject) { |e|
        expect(e.status).to eq 422
      }
    end
  end

  context 'with a roster home inside a dude folder' do
    let(:start) { File.join(home, 'p') }
    let(:data) do
      {
        'doms' => {},
        'silos' => {
          'walter' => {
            'id' => 'w',
            'home' => File.join(start, '.claude', 'dudes', 'walter')
          }
        }
      }
    end

    before do
      FileUtils.mkdir_p(File.join(start, '.claude'))
      File.write(
        File.join(start, '.claude', 'settings.json'),
        JSON.dump('permissions' => { 'defaultMode' => 'bypassPermissions' })
      )
    end

    it 'names the start folder mode, not prompts on' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with a parked row whose folder names bypassPermissions' do
    let(:folder) { File.join(home, 'off') }
    let(:row) { { 'id' => 'd', 'cwd' => folder } }
    let(:data) { { 'doms' => {}, 'silos' => { 'walter' => { 'id' => 'w' } } } }

    before do
      FileUtils.mkdir_p(File.join(folder, '.claude'))
      File.write(
        File.join(folder, '.claude', 'settings.json'),
        JSON.dump('permissions' => { 'defaultMode' => 'bypassPermissions' })
      )
    end

    it 'names the folder of the row' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with a stopped job found by name and the skip flag' do
    let(:job) { %w[--dangerously-skip-permissions] }
    let(:job_session) { 'other' }

    before do
      stopped = {
        'id' => 'j', 'name' => 'walter', 'sessionId' => 'other',
        'state' => 'stopped'
      }
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) do |_, *a|
        a.empty? ? [] : [stopped]
      end
    end

    it 'names the start of that job' do
      expect(question('on walter')).to eq free('walter')
    end
  end

  context 'with a stopped job by name and a parked row' do
    let(:job) { %w[--permission-mode acceptEdits] }
    let(:job_session) { 'other' }
    let(:row) {
      {
        'id' => 'd', 'cwd' => home,
        'flags' => %w[--permission-mode bypassPermissions]
      }
    }

    before do
      stopped = {
        'id' => 'j', 'name' => 'walter', 'sessionId' => 'other',
        'state' => 'stopped'
      }
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) do |_, *a|
        a.empty? ? [] : [stopped]
      end
    end

    it 'takes the stopped job before the parked row' do
      expect(question('on walter')).to eq mode('walter', 'acceptEdits')
    end
  end

  [
    ['settings that are bad JSON', '{'],
    ['settings that are an array', '[]'],
    ['permissions that are not a hash', '{"permissions":"x"}']
  ].each do |title, text|
    context "with a start folder with #{title}" do
      let(:folder) { File.join(home, 'bad') }
      let(:data) do
        {
          'doms' => {},
          'silos' => { 'walter' => { 'id' => 'w', 'home' => folder } }
        }
      end

      before do
        FileUtils.mkdir_p(File.join(folder, '.claude'))
        File.write(File.join(folder, '.claude', 'settings.json'), text)
      end

      it 'says the mode is not known' do
        expect(question('on walter')).to eq(
          'This starts walter. dude does not know its permission mode and ' \
          'passes none: Claude starts with its own settings. y/n'
        )
      end
    end
  end

  context 'with a parked row and the job of its session with the skip flag' do
    let(:row) { { 'id' => 'd', 'cwd' => home } }
    let(:job) { %w[--dangerously-skip-permissions] }
    let(:job_session) { 'd' }

    it 'names the mode that Unpark gives the same row' do
      expect(question('on walter')).to eq free('walter')
      found = Dude::Dudes::Parked.new(parked).read['walter']
      flags = Dude::Dudes::Unpark.new('walter', Dude::Dudes::Parked.new(parked))
        .flags(found)
      expect(flags).to include(Dude::Dudes::Start::SKIP)
    end
  end

  context 'with a parked row whose id is a session id' do
    let(:session) { '1f23195b-1111-4222-8333-444455556666' }
    let(:row) {
      {
        'id' => session, 'cwd' => home,
        'flags' => %w[--permission-mode=bypassPermissions]
      }
    }

    it 'names the same mode that Unpark gives the same row' do
      expect(question('on walter')).to eq free('walter')
      found = Dude::Dudes::Parked.new(parked).read['walter']
      flags = Dude::Dudes::Unpark.new('walter', Dude::Dudes::Parked.new(parked))
        .flags(found)
      expect(flags).to include('--permission-mode=bypassPermissions')
    end
  end

  context 'with two stopped rows of one name' do
    before do
      rows = [
        {
          'id' => 'a1', 'name' => 'walter', 'sessionId' => 's1',
          'state' => 'stopped'
        },
        {
          'id' => 'b2', 'name' => 'walter', 'sessionId' => 's2',
          'state' => 'stopped'
        }
      ]
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) do |_, *a|
        a.empty? ? [] : rows
      end
    end

    it 'fails with the sessions and no trace' do
      expect { question('on walter') }.to raise_error(
        Dude::Guide::Failed, "failed: walter: 2 sessions: a1, b2\n"
      )
    end
  end

  context 'with no folder at all' do
    let(:data) { { 'doms' => {}, 'silos' => { 'walter' => { 'id' => 'w' } } } }

    it 'fails with the line of the shell and asks nothing' do
      expect { question('on walter') }.to raise_error(
        Dude::Guide::Failed, "failed: walter: no folder\n"
      )
    end
  end

  [nil, false].each do |value|
    context "with user settings whose permissions is #{value.inspect}" do
      let(:settings) { { 'permissions' => value } }

      it 'says the mode is not known' do
        expect(question('on walter')).to eq(
          'This starts walter. dude does not know its permission mode and ' \
          'passes none: Claude starts with its own settings. y/n'
        )
      end
    end
  end

  def shell(line)
    words = line.split(' ', -1)
    Dude::Helpers::Cli.checked(words, registry)
    Dude::Helpers::SwitchCommand.new(words, registry).targets(takeover: false)
  rescue Dude::Refusal => e
    e.message
  end

  def registry = Dude::Transcript::DudeRegistry.new.tap(&:load)

  def page(line)
    question(line)
  rescue Dude::Guide::Failed => e
    e.message
  end

  context 'with two live rows of one name and a roster row, the real command' do
    before do
      rows = [
        { 'id' => 'l1', 'name' => 'walter', 'sessionId' => 's1', 'pid' => 1 },
        { 'id' => 'l2', 'name' => 'walter', 'sessionId' => 's2', 'pid' => 2 }
      ]
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { rows }
    end

    it 'says what the shell says' do
      expect(shell('on walter')).to eq 'failed: more than one dude named walter'
      expect { question('on walter') }.to raise_error(
        Dude::Guide::Failed, "failed: more than one dude named walter\n"
      )
    end
  end

  context 'with two live rows of one name and no roster, the real command' do
    let(:data) { { 'doms' => {}, 'silos' => {} } }

    before do
      rows = [
        { 'id' => 'l1', 'name' => 'walter', 'sessionId' => 's1', 'pid' => 1 },
        { 'id' => 'l2', 'name' => 'walter', 'sessionId' => 's2', 'pid' => 2 }
      ]
      allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { rows }
    end

    it 'says what the shell says' do
      expect(shell('on walter')).to eq 'failed: more than one dude named walter'
      expect(page('on walter')).to eq(
        "failed: more than one dude named walter\n"
      )
    end
  end

  context 'with an off row and the session id typed, the real command' do
    let(:session) { '1f23195b-1111-4222-8333-444455556666' }
    let(:row) { { 'id' => session, 'cwd' => home } }

    it 'refuses the session in the page and starts nothing' do
      expect(Dude::Dudes::JobId).not_to receive(:launch)
      expect { question("on #{session}") }.to raise_error(
        Dude::Guide::Reject, Dude::Guide::Typed::BOOK
      )
    end
  end

  it 'writes nothing for the question' do
    before = snapshot
    question('on walter')
    expect(snapshot).to eq before
  end
end
