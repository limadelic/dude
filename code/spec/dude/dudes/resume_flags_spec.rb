require_relative '../../../lib/dude/bin'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/resume_flags'

describe Dude::Dudes::ResumeFlags do
  include RR::DSL

  let(:home) { '/fixture/home/robin' }
  let(:known) { { 'robin' => { 'home' => home } } }
  let(:registry) do
    Object.new.tap { |roster| stub(roster).known_rows { known } }
  end
  let(:disk) { ["#{home}/CLAUDE.md", "#{home}/CLAUDE.local.md"] }
  let(:skip) { '--dangerously-skip-permissions' }

  before do
    stub(File).file? { |path| disk.include?(path) }
  end

  it 'gives the settings with both hooks when both files are there' do
    expect(described_class.settings('robin', registry))
      .to eq(['--settings', Dude::Dudes::Start.settings(home)])
  end

  it 'gives the settings and the skip flag once when both files are there' do
    expect(described_class.flags('robin', registry)).to eq(
      ['--settings', Dude::Dudes::Start.settings(home), skip]
    )
  end

  context 'when no file is there and the dude has a home' do
    let(:disk) { [] }

    it 'gives the skip flag and no settings' do
      expect(described_class.flags('robin', registry)).to eq([skip])
    end
  end

  context 'when only one file is there' do
    let(:disk) { ["#{home}/CLAUDE.local.md"] }

    it 'gives the settings with only that hook' do
      only = Dude::Dudes::Start.settings(home, ['CLAUDE.local.md'])
      expect(described_class.settings('robin', registry))
        .to eq(['--settings', only])
    end
  end

  context 'when no file is there' do
    let(:disk) { [] }

    it 'gives no flags' do
      expect(described_class.settings('robin', registry)).to eq([])
    end
  end

  context 'when the dude has no home' do
    let(:known) { {} }

    it 'gives no flags' do
      expect(described_class.settings('robin', registry)).to eq([])
    end
  end
end
