require 'rubocop'
require 'rubocop/rspec/support'
require 'fileutils'
require 'tmpdir'
require_relative '../../cops/files_per_folder'

RSpec.describe RuboCop::Cop::Dude::FilesPerFolder, :config do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) do
    {
      'Roots' => %w[lib spec features],
      'Files' => ['*.rb', '*.feature'],
      'Skip' => ['lib', 'features/fixtures*', 'spec/fixtures*'],
      'Min' => 3,
      'Max' => 15
    }
  end

  around do |example|
    Dir.mktmpdir { |dir| Dir.chdir(dir) { example.run } }
  end

  def make(folder, count, ext = '.rb')
    FileUtils.mkdir_p(folder)
    count.times { |i| FileUtils.touch(File.join(folder, "f#{i}#{ext}")) }
  end

  def offenses
    inspect_source('x = 1').map(&:message)
  end

  def line(folder, count)
    "#{folder} has #{count} files, 3 to 15 is right"
  end

  it 'flags a folder with 2 files' do
    make('lib/a', 2)
    expect(offenses).to eq([line('lib/a', 2)])
  end

  it 'flags a folder with 1 file in the singular' do
    make('lib/a', 1)
    expect(offenses).to eq(['lib/a has 1 file, 3 to 15 is right'])
  end

  it 'flags a folder with 16 files' do
    make('lib/a', 16)
    expect(offenses).to eq([line('lib/a', 16)])
  end

  it 'accepts folders with 3 and 15 files' do
    make('lib/a', 3)
    make('lib/b', 15)
    expect(offenses).to eq([])
  end

  it 'names each bad folder on its own line' do
    make('lib/a', 2)
    make('lib/b', 16)
    expect(offenses).to eq([[line('lib/a', 2), line('lib/b', 16)].join("\n")])
  end

  it 'accepts a folder with only subfolders' do
    make('lib/a/b', 3)
    expect(offenses).to eq([])
  end

  it 'flags a root with 2 files' do
    make('spec', 2)
    expect(offenses).to eq([line('spec', 2)])
  end

  it 'does not count other file types' do
    make('lib/a', 2)
    make('lib/a', 5, '.js')
    make('lib/a', 5, '.md')
    expect(offenses).to eq([line('lib/a', 2)])
  end

  it 'passes a skipped root but checks its subfolders' do
    make('lib', 2)
    make('lib/a', 2)
    expect(offenses).to eq([line('lib/a', 2)])
  end

  it 'skips every folder below a pattern with a star' do
    make('features/fixtures/a', 20)
    make('features/fixtures/a/b', 20)
    expect(offenses).to eq([])
  end

  it 'skips the spec fixtures' do
    make('spec/fixtures/a', 2)
    expect(offenses).to eq([])
  end

  it 'changes the checksum when a file is added' do
    make('lib/a', 3)
    before = described_class.new(config).external_dependency_checksum
    make('lib/a', 1, '.feature')
    after = described_class.new(config).external_dependency_checksum
    expect(after).not_to eq(before)
  end
end
