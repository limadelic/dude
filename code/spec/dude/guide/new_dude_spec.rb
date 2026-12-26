require 'json'
require 'tmpdir'
require 'dude/guide/new_dude'

RSpec.describe Dude::Guide::NewDude do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:rug) { File.join(home, 'rug') }
  let(:live) { [] }
  let(:data) { { 'doms' => {}, 'silos' => { 'donny' => { 'id' => 'd' } } } }
  let(:roster) { File.join(ENV.fetch('HOME'), 'roster.json') }

  before do
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { live }
    allow(Dir).to receive(:pwd).and_return(rug)
  end

  def question(line) = described_class.new(line.split(' ', -1)).question

  def text(name, folder = '~/rug')
    "This makes #{name} in #{folder} and starts it with no permission " \
      'prompts: it changes files and runs commands without asking you. y/n'
  end

  def moving(old, free, name = 'walter', folder = '~/rug')
    "An old dude has the name #{old}, so it gets the name #{free}. " \
      "This makes a new #{name} in #{folder} and starts it with no " \
      'permission prompts: it changes files and runs commands without ' \
      'asking you. y/n'
  end

  def refusal(line)
    question(line)
  rescue Dude::Guide::Reject => e
    [e.status, e.message]
  end

  def snapshot
    Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).sort.map do |path|
      [path, File.file?(path) ? File.read(path) : nil]
    end
  end

  def run_new(name)
    allow(Dude::Dudes::Start).to receive(:new).and_return(double(call: 'id'))
    allow(Dude::Dudes::TranscriptWait)
      .to receive(:new).and_return(double(call: true))
    registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
    Dude::Dudes::Creation.new(name, nil, registry, nil).call
  end

  def roster_names
    JSON.parse(File.read(roster)).fetch('silos').keys
  end

  {
    'new' => 'dude', 'new color red' => 'dude', 'new walter' => 'walter',
    'new @walter' => 'walter', 'new walter color red' => 'walter',
    'new kent.walter' => 'kent.walter', 'new 42' => '42',
    'new @color red' => 'dude'
  }.each do |line, name|
    it "asks for #{line.inspect}" do
      expect(question(line)).to eq text(name)
    end
  end

  [
    '', 'new ', 'new on', 'new eli', 'new @eli', 'new color',
    'new color gren', 'new walter color',
    'new walter color gren', 'new walter please', 'new walter donny',
    'new solo walter', 'new solo walter dom fig', 'new walter dom fig',
    'new fork kit', 'new fork', 'new core', 'new dom fig x', 'new -x',
    'new walter ⑂ kit', 'new ..', 'new ../walter', "new wal\nter", 'new @',
    'ne walter', 'on walter', 'off walter', 'mv walter donny', 'rm walter'
  ].each do |line|
    it "refuses #{line.inspect}" do
      book = %w[new on off mv rm].include?(line.split.first)
      text = book ? Dude::Guide::Typed::BOOK : Dude::Guide::Typed::REFUSED
      expect(refusal(line)).to eq [422, text]
    end
  end

  it 'fails for a name that is there' do
    expect { question('new donny') }.to raise_error(
      Dude::Guide::Failed, "failed: donny is there already\n"
    )
  end

  it 'writes nothing before the y' do
    before = snapshot
    question('new walter')
    expect(snapshot).to eq before
  end

  context 'when the name is removed and the old one moves aside' do
    let(:data) do
      silos = { 'donny' => { 'id' => 'd' }, 'dude' => { 'removed' => true } }
      { 'doms' => {}, 'silos' => silos }
    end

    it 'asks to move the old one to the next free name' do
      expect(question('new')).to eq moving('dude', 'dude1', 'dude')
    end

    it 'asks with the tilde folder of the old one too' do
      allow(Dir).to receive(:pwd).and_return(File.join(home, 'demo'))
      expect(question('new')).to eq moving('dude', 'dude1', 'dude', '~/demo')
    end

    it 'writes nothing before the y, though the run moves the folders' do
      before = snapshot
      question('new')
      expect(snapshot).to eq before
    end
  end

  context 'when a removed Walter is the twin of the name' do
    let(:data) do
      silos = { 'donny' => { 'id' => 'd' }, 'Walter' => { 'removed' => true } }
      { 'doms' => {}, 'silos' => silos }
    end

    before { allow(Dir).to receive(:pwd).and_return(File.join(home, 'demo')) }

    it 'asks with the name the run gives' do
      expect(question('new walter'))
        .to eq moving('Walter', 'Walter1', 'walter', '~/demo')
      run_new('walter')
      expect(roster_names).to include('walter', 'Walter1')
    end
  end

  context 'when a removed walter is the name' do
    let(:data) do
      silos = { 'donny' => { 'id' => 'd' }, 'walter' => { 'removed' => true } }
      { 'doms' => {}, 'silos' => silos }
    end

    before { allow(Dir).to receive(:pwd).and_return(File.join(home, 'demo')) }

    it 'asks with the name the run gives' do
      expect(question('new walter'))
        .to eq moving('walter', 'walter1', 'walter', '~/demo')
      run_new('walter')
      expect(roster_names).to include('walter', 'walter1')
    end
  end

  context 'when the twin of the name is there' do
    let(:data) do
      silos = { 'donny' => { 'id' => 'd' }, 'Walter' => { 'id' => 'w' } }
      { 'doms' => {}, 'silos' => silos }
    end

    it 'fails with the twin name and asks nothing' do
      expect { question('new walter') }.to raise_error(
        Dude::Guide::Failed, "failed: Walter is there already\n"
      )
    end
  end

  context 'when the name and its twin are both there' do
    let(:live) { [{ 'name' => 'walter' }] }
    let(:data) do
      silos = { 'donny' => { 'id' => 'd' }, 'Walter' => { 'id' => 'w' } }
      { 'doms' => {}, 'silos' => silos }
    end

    it 'fails with the twin name, as the run does' do
      expect { question('new walter') }.to raise_error(
        Dude::Guide::Failed, "failed: Walter is there already\n"
      )
    end
  end

  context 'when the default names are taken' do
    let(:live) { [{ 'name' => 'dude' }, { 'name' => 'dude1' }] }

    it 'asks with the next free name' do
      expect(question('new')).to eq text('dude2')
    end

    it 'asks with the tilde folder for the second line too' do
      allow(Dir).to receive(:pwd).and_return(File.join(home, 'demo'))
      expect(question('new')).to eq text('dude2', '~/demo')
    end
  end

  it 'asks with the folder of the dom of the home' do
    allow(Dir).to receive(:pwd).and_return("#{rug}/.claude/dudes/donny")
    expect(question('new walter')).to eq text('walter')
  end

  context 'where the folder is' do
    def folder_text(path)
      allow(Dir).to receive(:pwd).and_return(path)
      question('new walter')
    end

    it 'is a tilde for the home itself' do
      expect(folder_text(home)).to eq text('walter', '~')
    end

    it 'is a tilde for a folder in the home' do
      expect(folder_text(File.join(home, 'demo')))
        .to eq text('walter', '~/demo')
    end

    it 'is a tilde for a folder two levels deep' do
      expect(folder_text(File.join(home, 'demo', 'rug')))
        .to eq text('walter', '~/demo/rug')
    end

    it 'is the full path outside the home' do
      expect(folder_text('/elsewhere/rug'))
        .to eq text('walter', '/elsewhere/rug')
    end

    it 'is the full path for a folder that only starts like the home' do
      expect(folder_text("#{home}other"))
        .to eq text('walter', "#{home}other")
    end

    it 'is a tilde when the home is a link and the folder is resolved' do
      saved = ENV.fetch('HOME')
      Dir.mktmpdir do |real|
        FileUtils.mkdir_p(File.join(real, 'rug'))
        Dir.mktmpdir do |dir|
          link = File.join(dir, 'home')
          File.symlink(real, link)
          ENV['HOME'] = link
          expect(folder_text(File.realpath(File.join(link, 'rug'))))
            .to eq text('walter', '~/rug')
        end
      end
    ensure
      ENV['HOME'] = saved
    end
  end

  context 'when the caller is in a dom' do
    let(:doms) { { 'fig' => { 'path' => "#{rug}/lane" } } }
    let(:data) do
      { 'doms' => doms, 'silos' => { 'donny' => { 'dom' => 'fig' } } }
    end

    before do
      allow_any_instance_of(Dude::Local::Session)
        .to receive(:name).and_return('donny')
    end

    it 'asks with the folder of the dom' do
      expect(question('new walter')).to eq text('walter', '~/rug/lane')
    end

    context 'when the dom is unknown' do
      let(:doms) { {} }

      it 'refuses with 422 and prints nothing' do
        expect { @answer = refusal('new walter') }.not_to output.to_stderr
        expect(@answer).to eq [422, "failed: unknown dom: fig\n"]
      end
    end
  end

  it 'refuses when claude is not there' do
    allow_any_instance_of(Dude::Loops::Agents)
      .to receive(:rows).and_raise(Dude::Dudes::Claude::Missing)
    expect(refusal('new')).to eq [422, "claude is not on PATH\n"]
  end
end
