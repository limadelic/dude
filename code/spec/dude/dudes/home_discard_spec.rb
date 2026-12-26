require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

describe Dude::Dudes::Home do
  let(:folder) { Dir.mktmpdir('discard') }
  let(:home_path) { File.join(folder, '.claude', 'dudes', 'walter') }
  let(:home) { described_class.new(folder, nil, 'walter') }

  def bytes = Dir.glob("#{home_path}/*").to_h { [_1, File.binread(_1)] }

  def kate(file, text)
    FileUtils.mkdir_p(home_path)
    File.write(File.join(home_path, file), text)
  end

  it 'takes the home away when the command made it' do
    home.make
    home.discard
    expect(File.exist?(home_path)).to be false
    expect(File.exist?(File.join(folder, '.claude'))).to be false
  end

  it 'keeps both files of another dude byte for byte' do
    kate('CLAUDE.md', "kate's claude\n")
    kate('CLAUDE.local.md', "kate's local\n")
    before = bytes
    home.make
    home.discard
    expect(bytes).to eq before
  end

  it 'keeps the CLAUDE.md of another and takes only the new local file' do
    kate('CLAUDE.md', "kate's claude\n")
    home.make
    home.discard
    expect(bytes).to eq({ "#{home_path}/CLAUDE.md" => "kate's claude\n" })
  end

  it 'does nothing when the command never made the home' do
    kate('CLAUDE.md', "kate's claude\n")
    before = bytes
    home.discard
    expect(bytes).to eq before
  end
end
