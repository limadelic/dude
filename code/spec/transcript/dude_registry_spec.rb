require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/dude_registry'

describe Dude::Transcript::DudeRegistry do
  include RR::DSL
  let(:sut) { described_class.new(registry_path) }

  let(:registry_path) { '/home/user/.claude/silos.json' }
  let(:dudes_data) do
    {
      'silos' => {
        'alpha' => {
          'id' => 'uuid-alpha',
          'dom' => 'alpha',
          'home' => '/home/someone/alpha',
          'color' => 'orange',
          'emoji' => '🤠'
        },
        'beta' => {
          'id' => 'uuid-beta',
          'dom' => 'alpha',
          'home' => '/home/someone/beta',
          'color' => 'blue'
        },
        'alpha.kent' => {
          'id' => 'uuid-gamma',
          'dom' => 'alpha',
          'home' => '/home/someone/gamma',
          'color' => 'green',
          'emoji' => '🏅'
        }
      }
    }
  end

  describe '#load' do
    context 'when registry file exists with valid JSON' do
      before do
        stub(File).exist?(registry_path) { true }
        stub(JSON).load_file(registry_path) { dudes_data }
      end

      it 'loads registry from file' do
        sut.load

        roster = sut.roster
        expect(roster).to have_key('alpha')
        expect(roster).to have_key('beta')
        expect(roster).to have_key('alpha.kent')
      end

      it 'provides dude id by name' do
        sut.load

        expect(sut.dude_id('alpha')).to eq('uuid-alpha')
        expect(sut.dude_id('beta')).to eq('uuid-beta')
      end
    end

    context 'when registry file does not exist' do
      before do
        stub(File).exist?(registry_path) { false }
      end

      it 'returns empty roster' do
        sut.load

        expect(sut.roster).to eq({})
      end
    end

    context 'when JSON is invalid' do
      before do
        stub(File).exist?(registry_path) { true }
        stub(JSON).load_file(registry_path) { raise JSON::ParserError.new('bad json') }
      end

      it 'returns empty roster on parse error' do
        sut.load

        expect(sut.roster).to eq({})
      end
    end

    context 'when file raises unexpected error' do
      before do
        stub(File).exist?(registry_path) { true }
        err = StandardError.new('unexpected')
        stub(JSON).load_file(registry_path) { raise err }
      end

      it 'returns empty roster on error' do
        sut.load

        expect(sut.roster).to eq({})
      end
    end
  end

  describe 'default path' do
    let(:class_path) { '/class/path/silos.json' }

    before do
      @default_path = described_class.path
      described_class.path = class_path
      stub(File).exist?(class_path) { true }
      stub(JSON).load_file(class_path) { dudes_data }
    end

    after { described_class.path = @default_path }

    it 'reads the roster from the class path' do
      registry = described_class.new.tap(&:load)

      expect(registry.roster).to have_key('alpha')
    end
  end

  describe 'roster path' do
    let(:old_file) { 'dude/silos/silo/.claude/skills/silo/silos.json' }
    let(:new_file) { '.claude/dude/roster.json' }

    around do |example|
      Dir.mktmpdir do |home|
        saved = ENV.fetch('HOME', nil)
        ENV['HOME'] = home
        @home = home
        begin
          example.run
        ensure
          ENV['HOME'] = saved
        end
      end
    end

    before do
      @saved_path = described_class.path
      described_class.path = nil
    end

    after { described_class.path = @saved_path }

    def write(relative)
      path = File.join(@home, relative)
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, '{}')
    end

    it 'is the state folder when there is no roster file' do
      expect(described_class.path).to eq File.join(@home, new_file)
    end

    it 'is the old file when only the old file is there' do
      write(old_file)
      expect(described_class.path).to eq File.join(@home, old_file)
    end

    it 'is the state folder when both files are there' do
      write(old_file)
      write(new_file)
      expect(described_class.path).to eq File.join(@home, new_file)
    end
  end

  describe '#dude_id' do
    before { stub(File).exist?(registry_path) { true } }

    context 'with loaded registry' do
      before do
        stub(JSON).load_file(registry_path) { dudes_data }
        sut.load
      end

      it 'returns dude id for known name' do
        expect(sut.dude_id('alpha')).to eq('uuid-alpha')
      end

      it 'returns nil for unknown name' do
        expect(sut.dude_id('unknown')).to be_nil
      end
    end

    context 'with empty registry' do
      before do
        stub(JSON).load_file(registry_path) { { 'silos' => {} } }
        sut.load
      end

      it 'returns nil for any name' do
        expect(sut.dude_id('alpha')).to be_nil
      end
    end
  end

  describe '#emoji' do
    before { stub(File).exist?(registry_path) { true } }

    context 'with loaded registry' do
      before do
        stub(JSON).load_file(registry_path) { dudes_data }
        sut.load
      end

      it 'returns emoji for dude with emoji field' do
        expect(sut.emoji('alpha')).to eq('🤠')
      end

      it 'returns nil when emoji field is absent' do
        expect(sut.emoji('beta')).to be_nil
      end

      it 'returns nil for unknown name' do
        expect(sut.emoji('unknown')).to be_nil
      end
    end

    context 'with empty registry' do
      before do
        stub(JSON).load_file(registry_path) { { 'silos' => {} } }
        sut.load
      end

      it 'returns nil for any name' do
        expect(sut.emoji('alpha')).to be_nil
      end
    end
  end

  describe '#roster' do
    context 'before load is called' do
      before do
        stub(File).exist?(registry_path) { false }
      end

      it 'returns empty roster' do
        expect(sut.roster).to eq({})
      end
    end

    context 'after load is called' do
      before do
        stub(File).exist?(registry_path) { true }
        stub(JSON).load_file(registry_path) { dudes_data }
        sut.load
      end

      it 'returns all dude names from registry' do
        roster = sut.roster
        expect(roster.keys).to contain_exactly('alpha', 'beta', 'alpha.kent')
      end

      it 'returns dude data for each name' do
        roster = sut.roster
        expect(roster['alpha']['id']).to eq('uuid-alpha')
        expect(roster['beta']['home']).to eq('/home/someone/beta')
      end
    end
  end

  describe '#doms' do
    let(:doms_data) do
      { 'doms' => { 'alpha' => { 'label' => '~/dom/alpha🅰' } } }
    end

    context 'before load is called' do
      before do
        stub(File).exist?(registry_path) { false }
      end

      it 'returns empty doms' do
        expect(sut.doms).to eq({})
      end
    end

    context 'after load is called' do
      before do
        stub(File).exist?(registry_path) { true }
        stub(JSON).load_file(registry_path) { doms_data }
        sut.load
      end

      it 'returns the doms from registry' do
        expect(sut.doms).to eq(doms_data['doms'])
      end
    end
  end

  describe '#all_doms' do
    context 'before load is called' do
      it 'returns empty doms' do
        expect(sut.all_doms).to eq({})
      end
    end
  end

  describe 'with custom path' do
    let(:custom_path) { '/custom/path/silos.json' }
    let(:sut) { described_class.new(custom_path) }

    before do
      stub(File).exist?(custom_path) { true }
      stub(JSON).load_file(custom_path) { dudes_data }
    end

    it 'uses injected path instead of default' do
      sut.load

      expect(sut.roster).to have_key('alpha')
    end
  end

  describe 'removed rows' do
    let(:marked_data) do
      {
        'silos' => {
          'otter' => {
            'id' => 'uuid-otter', 'dom' => 'plum', 'removed' => true
          },
          'heron' => { 'id' => 'uuid-heron', 'dom' => 'plum' }
        },
        'doms' => {
          'plum' => { 'label' => '~/dom/plum🍑' },
          'gull' => { 'label' => '~/dom/gull🐦', 'removed' => true }
        }
      }
    end

    before do
      stub(File).exist?(registry_path) { true }
      stub(JSON).load_file(registry_path) { marked_data }
    end

    it 'leaves the marked dude out of the roster' do
      sut.load

      expect(sut.roster.keys).to eq(['heron'])
    end

    it 'leaves the marked dom out of the doms' do
      sut.load

      expect(sut.doms.keys).to eq(['plum'])
    end

    it 'gives the names of the marked dudes' do
      sut.load

      expect(sut.removed).to eq(['otter'])
    end

    it 'knows the marked dudes by their rows' do
      sut.load

      expect(sut.known_rows.keys).to include('heron', 'otter')
      expect(sut.known_rows['otter']).to eq(marked_data['silos']['otter'])
    end

    it 'shows the marked dude in the plain roster' do
      sut.load

      expect(sut.plain_roster.keys).to eq(['heron', 'otter'])
    end

    it 'shows a removed row made by hand, with no dom and no home' do
      marked_data['silos']['wren'] = { 'id' => 'uuid-wren', 'removed' => true }
      sut.load

      expect(sut.plain_roster.keys).to eq(['heron', 'otter', 'wren'])
    end

    context 'when the marked row is a fork' do
      let(:marked_data) do
        {
          'silos' => {
            'heron' => { 'id' => 'uuid-heron', 'dom' => 'plum' },
            'heron ⑂ kit' => {
              'dom' => 'plum', 'parent' => 'heron', 'fork' => 'kit',
              'removed' => true
            }
          },
          'doms' => { 'plum' => { 'label' => '~/dom/plum🍑' } }
        }
      end

      it 'leaves the marked fork out of the plain roster' do
        sut.load

        expect(sut.plain_roster.keys).to eq(['heron'])
      end

      it 'keeps the marked fork in the known rows' do
        sut.load

        expect(sut.known_rows.keys).to eq(['heron', 'heron ⑂ kit'])
      end
    end

    context 'when the marked dude is in a removed dom' do
      let(:marked_data) do
        {
          'silos' => {
            'otter' => {
              'id' => 'uuid-otter', 'dom' => 'gull', 'removed' => true
            }
          },
          'doms' => {
            'gull' => { 'label' => '~/dom/gull🐦', 'removed' => true }
          }
        }
      end

      it 'keeps the dude in the known rows' do
        sut.load

        expect(sut.known_rows.keys).to eq(['otter'])
      end

      it 'shows the dude in the plain roster' do
        sut.load

        expect(sut.plain_roster.keys).to eq(['otter'])
      end
    end

    context 'when the dom of a dude is removed' do
      let(:marked_data) do
        {
          'silos' => {
            'fern' => { 'id' => 'uuid-fern', 'dom' => 'gull' },
            'otter' => {
              'id' => 'uuid-otter', 'dom' => 'plum', 'removed' => true
            },
            'heron' => { 'id' => 'uuid-heron', 'dom' => 'plum' }
          },
          'doms' => {
            'plum' => { 'label' => '~/dom/plum🍑' },
            'gull' => { 'label' => '~/dom/gull🐦', 'removed' => true }
          }
        }
      end

      it 'leaves the dude of the removed dom out of the roster' do
        sut.load

        expect(sut.roster.keys).to eq(['heron'])
      end

      it 'gives the dude of the removed dom as removed' do
        sut.load

        expect(sut.removed).to eq(['fern', 'otter'])
      end

      it 'shows the dude of the removed dom in the plain roster' do
        sut.load

        expect(sut.plain_roster.keys)
          .to contain_exactly('heron', 'fern', 'otter')
      end
    end

    context 'when the dom of a dude has no row' do
      let(:marked_data) do
        {
          'silos' => {
            'kite' => { 'id' => 'uuid-kite', 'dom' => 'moss' },
            'wren' => { 'id' => 'uuid-wren' }
          },
          'doms' => { 'plum' => { 'label' => '~/dom/plum🍑' } }
        }
      end

      it 'keeps the dude in the roster' do
        sut.load

        expect(sut.roster.keys).to contain_exactly('kite', 'wren')
      end

      it 'gives no removed names' do
        sut.load

        expect(sut.removed).to eq([])
      end
    end
  end

  describe '#retired' do
    let(:marked_data) do
      {
        'silos' => {
          'otter' => {
            'id' => 'uuid-otter', 'dom' => 'plum', 'removed' => true
          },
          'heron' => { 'id' => 'uuid-heron', 'dom' => 'plum' }
        },
        'doms' => { 'plum' => { 'label' => '~/dom/plum🍑' } }
      }
    end
    let(:retired) { sut.retired }

    before do
      stub(File).exist?(registry_path) { true }
      stub(JSON).load_file(registry_path) { marked_data }
    end

    it 'has the removed dudes as its roster' do
      expect(retired.roster.keys).to eq(['otter'])
    end

    it 'has the other dudes as its removed names' do
      expect(retired.removed).to eq(['heron'])
    end

    it 'keeps the doms' do
      expect(retired.doms.keys).to eq(['plum'])
    end

    context 'when a dom is marked' do
      let(:marked_data) do
        {
          'silos' => {},
          'doms' => {
            'gull' => { 'label' => '~/dom/gull🐦', 'removed' => true }
          }
        }
      end

      it 'keeps the marked dom too' do
        expect(retired.doms.keys).to eq(['gull'])
      end
    end

    context 'when the dom of a dude is removed' do
      let(:marked_data) do
        {
          'silos' => {
            'fern' => { 'id' => 'uuid-fern', 'dom' => 'gull' },
            'otter' => {
              'id' => 'uuid-otter', 'dom' => 'plum', 'removed' => true
            }
          },
          'doms' => {
            'plum' => { 'label' => '~/dom/plum🍑' },
            'gull' => { 'label' => '~/dom/gull🐦', 'removed' => true }
          }
        }
      end

      it 'leaves the dude of the removed dom out of the retired roster' do
        expect(retired.roster.keys).to eq(['otter'])
      end
    end
  end

  describe '#known' do
    let(:marked_data) do
      {
        'silos' => {
          'otter' => {
            'id' => 'uuid-otter', 'dom' => 'plum', 'removed' => true
          },
          'heron' => { 'id' => 'uuid-heron', 'dom' => 'plum' }
        },
        'doms' => {}
      }
    end

    before do
      stub(File).exist?(registry_path) { true }
      stub(JSON).load_file(registry_path) { marked_data }
    end

    it 'has the roster names and the removed names' do
      sut.load
      expect(sut.known).to eq(['heron', 'otter'])
    end

    it 'has every dude of the file in the retired view' do
      expect(sut.retired.known).to eq(['otter', 'heron'])
    end
  end

  describe 'loading real JSON file' do
    let(:temp_file) { "/tmp/silos_#{$$}_#{Time.now.to_i}.json" }
    let(:sut) { described_class.new(temp_file) }

    before do
      File.write(temp_file, JSON.generate(dudes_data))
    end

    after do
      File.delete(temp_file) if File.exist?(temp_file)
    end

    it 'loads actual JSON file without mocking' do
      sut.load

      expect(sut.roster).to have_key('alpha')
      expect(sut.dude_id('beta')).to eq('uuid-beta')
    end
  end
end
