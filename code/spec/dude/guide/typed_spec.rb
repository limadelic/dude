require 'tmpdir'
require 'dude/guide/typed'

RSpec.describe Dude::Guide::Typed do
  let(:roster) do
    path = File.join(Dir.mktmpdir, 'roster.json')
    dudes = { 'walter' => { 'id' => 'w' }, 'kent.donny' => { 'id' => 'd' } }
    File.write(path, JSON.dump('silos' => dudes, 'doms' => { 'xvcd' => {} }))
    path
  end

  before do
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
  end

  def words(line) = described_class.words(line)

  def refused?(line)
    expect { words(line) }.to raise_error(Dude::Guide::Reject) { |error|
      expect(error.status).to eq 422
    }
  end

  it 'gives the words after dude' do
    expect(words('dude ls cores')).to eq %w[ls cores]
  end

  it 'refuses each short form of a Cli word' do
    reads = Dude::Guide::ReadShapes::SHAPES.select(&:one?).flatten
    Dude::Guide::ReadShapes.cli_words.each do |word|
      starts = (1..word.size).map { word[0, _1] } - reads
      starts.each { |start| refused?("dude #{start}") }
    end
  end

  it 'refuses a dash word after a read' do
    ['dude global -h', 'dude global --x', 'dude global -rm', 'dude -h']
      .each { |line| refused?(line) }
  end

  context 'with dudes named like commands' do
    let(:roster) do
      path = File.join(Dir.mktmpdir, 'roster.json')
      dudes = { 'yolo' => { 'id' => 'y' }, 'on' => { 'id' => 'o' } }
      File.write(path, JSON.dump('silos' => dudes, 'doms' => {}))
      path
    end

    it 'refuses a command word as a dude name' do
      lines = [
        'dude yolo', 'dude on', 'dude @yolo', 'dude @on', 'dude local yolo',
        'dude yolo local', 'dude cat on', 'dude role on', 'dude on role',
        'dude bar yolo'
      ]
      lines.each { |line| refused?(line) }
    end
  end

  context 'with a dude named like each word of Cli' do
    let(:cli) do
      Dude::Helpers::Cli.all_commands.keys + Dude::Helpers::Cli.map.keys
    end
    let(:roster) do
      path = File.join(Dir.mktmpdir, 'roster.json')
      dudes = cli.to_h { [_1, { 'id' => _1 }] }
      File.write(path, JSON.dump('silos' => dudes, 'doms' => {}))
      path
    end

    it 'takes a Cli word as its read only and never as a name' do
      cli.reject { _1.start_with?('-') }.each do |word|
        read = Dude::Guide::ReadShapes::SHAPES.include?([word])
        expect(Dude::Guide::ReadShapes.new.allow?([word])).to eq read
        expect(Dude::Guide::ReadShapes.new.allow?(["@#{word}"])).to be false
      end
    end
  end

  [
    'dude help', 'dude help ls', 'dude version', 'dude ls', 'dude ls cores',
    'dude ls dons', 'dude ls solos', 'dude ls idols', 'dude ls forks',
    'dude doms', 'dude role', 'dude walter role',
    'dude gig', 'dude walter gig',
    'dude global', 'dude global riley', 'dude global short',
    'dude global shortcuts', 'dude global extra',
    'dude cat', 'dude bar', 'dude bar context', 'dude bar models',
    'dude bar account', 'dude bar pomo', 'dude bar brain', 'dude bar usage',
    'dude eli', 'dude eli global', 'dude eli local', 'dude local',
    'dude local riley', 'dude local rules', 'dude local todo',
    'dude local plans', 'dude local walter', 'dude nags', 'dude loops'
  ].each do |line|
    it "accepts #{line.inspect}" do
      expect { words(line) }.not_to raise_error
    end
  end

  [
    'dude', 'dude rm walter', 'dude walter hello', 'dude nags text',
    'dude loops text', 'dude walter on', 'dude ls on',
    'dude ls;id', "dude 'ls", '', 'dude help rm', 'dude help walter',
    'dude bar on', 'dude pomo', 'dude bar nobody', 'dude bar context extra',
    'dude walter eli', 'dude eli walter', 'dude eli pr',
    'dude local riley some new text', 'dude loops rm', 'dude loops off',
    'dude role walter', 'dude gig walter',
    'dude walter local riley new words', 'dude nobody local',
    'dude nags off', 'dude nags rm', 'dude riley new words',
    'dude walter hello there',
    'dude global short extra', 'dude cat walter extra', 'dude cat riley',
    'dude cat walter', 'dude walter cat', 'dude riley', 'dude todo',
    'dude rules', 'dude plans', 'dude riley walter', 'dude walter riley',
    'dude plans walter', 'dude walter local',
    'dude walter', 'dude @walter', 'dude kent.donny',
    'dude walter extra', 'dude recap', 'dude transcript', 'dude guide',
    'dude news', 'dude yolo', 'dude walter cat riley extra',
    'dude walter local riley', 'dude walter local riley extra',
    'dude dom', 'dude dom nobody', 'dude dom xvcd', 'dude don xvcd',
    'dude mv walter donny', 'dude color walter red',
    'dude sort', 'dude hooks', 'dude version extra', 'ls', 'help',
    'dude yol', 'dude y', 'dude al', 'dude pu', 'dude su', 'dude un',
    'dude gui', 'dude ne', 'dude n', 'dude hom', 'dude no',
    'dude alley-pr', 'dude home_file', 'dude no_worktree', 'dude list',
    'dude message', 'dude on', 'dude off', 'dude new', 'dude rm',
    'dude lss foo', 'dude lss off', 'dude foo lss', 'dude -x', 'dude @lss',
    'dude "walter off"', "dude 'lss\toff'", "dude 'lss\u00a0off'",
    "dude 'lss\0off'", "dude ''", 'dude lss;id', 'dude 42', 'dude xvcd',
    'dude donny', 'lss', 'dude nobody', 'dude zzz', 'dude uninstall',
    'dude cores', 'dude dons', 'dude solos', 'dude idols', 'dude forks',
    'dude ls | id', 'dude ls & id', 'dude ls > out', 'dude ls < in',
    'dude ls `id`', 'dude ls $(id)', "dude ls\nid", 'dude global riley | id',
    'dude bar context; id', '; rm', 'dude ls && id'
  ].each do |line|
    it "refuses #{line.inspect}" do
      refused?(line)
    end
  end
end

describe Dude::Guide::Typed, 'the line of a refusal' do
  let(:roster) do
    path = File.join(Dir.mktmpdir, 'roster.json')
    dudes = { 'walter' => { 'id' => 'w' } }
    File.write(path, JSON.dump('silos' => dudes, 'doms' => {}))
    path
  end

  before do
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
  end

  def message(line)
    Dude::Guide::Typed.words(line)
  rescue Dude::Guide::Reject => error
    error.message
  end

  it 'says a book command does not run in here yet' do
    expect(message('dude on walter')).to eq Dude::Guide::Typed::BOOK
  end

  it 'says a dash word of a book command does not run in here yet' do
    expect(message('dude -rm walter')).to eq Dude::Guide::Typed::BOOK
  end

  it 'says the book has only its commands for a line that is not one' do
    expect(message('dude foo walter')).to eq Dude::Guide::Typed::REFUSED
    expect(message('ls -la')).to eq Dude::Guide::Typed::REFUSED
  end

  it 'says a word the command line knows does not run in here yet' do
    lines = [
      'dude on', 'dude off', 'dude mv walter donny', 'dude rm walter',
      'dude -rm walter', 'dude color walter red', 'dude bar change',
      'dude hooks'
    ]
    lines.each { expect(message(_1)).to eq Dude::Guide::Typed::BOOK }
  end

  it 'says a line that is not dude or not a word of dude is refused' do
    ['ls -la', 'foo', 'claude']
      .each { expect(message(_1)).to eq Dude::Guide::Typed::REFUSED }
  end
end
