require_relative '../spec_helper'
require_relative '../../lib/dude'
require_relative '../../lib/dude/dudes/pub'
require 'tmpdir'

describe Dude::Dudes::Pub do
  include RR::DSL

  let(:sut) { described_class.new(target: target) }
  let(:target) { '/proj/.claude' }

  describe '#pub' do
    let(:icon) { 'myicon' }
    let(:pub_target) { '/proj/.claude' }

    before do
      stub(FileUtils).mkdir_p
      stub(File).write
      stub(File).symlink
    end

    it 'returns provided icon' do
      expect(sut.pub(pub_target, icon)).to eq(icon)
    end

    it 'uses target as default icon' do
      expect(sut.pub(pub_target, nil)).to eq(pub_target)
    end
  end

  describe '#unpub' do
    let(:unpub_target) { '/proj/.claude' }

    before { stub(::Dude::Dudes::ProcessManager).kill_watchers }

    it 'checks global dudes directory' do
      mock(Dir).exist?.with(anything) { true }
      stub(Dir).children { [] }

      sut.unpub(unpub_target)
    end

    it 'exits early when global dir missing' do
      mock(Dir).exist?.with(anything) { false }

      sut.unpub(unpub_target)
    end

    context 'with a real global dir' do
      around do |example|
        Dir.mktmpdir do |dir|
          @dir = dir
          example.run
        end
      end

      let(:global) { File.join(@dir, 'global') }
      let(:project) { File.join(@dir, 'proj', '.claude') }
      let(:homes) { File.join(project, 'dudes') }
      let(:robin) { File.join(homes, 'robin') }

      before do
        stub_const('Dude::GLOBAL_DIR', global)
        FileUtils.mkdir_p([global, robin])
        File.write(File.join(robin, 'CLAUDE.local.md'), 'robin')
        File.write(File.join(homes, 'inbox.json'), '[]')
        File.write(File.join(homes, 'status.json'), '{}')
        File.symlink("#{project}/", File.join(homes, 'proj_dev'))
        File.symlink("#{project}/", File.join(global, 'proj'))
      end

      it 'keeps a home with all its files' do
        sut.unpub(project)

        expect(File.read(File.join(robin, 'CLAUDE.local.md'))).to eq('robin')
      end

      it 'removes inbox, status and sub links' do
        sut.unpub(project)

        expect(File.exist?(File.join(homes, 'inbox.json'))).to be false
        expect(File.exist?(File.join(homes, 'status.json'))).to be false
        expect(File.symlink?(File.join(homes, 'proj_dev'))).to be false
      end

      it 'removes the global link' do
        sut.unpub(project)

        expect(File.symlink?(File.join(global, 'proj'))).to be false
      end

      it 'removes the dudes folder when no home is left' do
        FileUtils.rm_rf(robin)

        sut.unpub(project)

        expect(Dir.exist?(homes)).to be false
      end
    end
  end

  describe '#sub' do
    let(:sub_target) { '/code' }
    let(:sub_name) { 'dev' }
    let(:parent_pub) { { name: 'dude', path: '/home/.claude/dudes' } }

    before do
      stub(Dude::Dudes::PubFinder).find_nearest_pub { parent_pub }
      stub(FileUtils).mkdir_p
      stub(File).write
      stub(File).symlink
    end

    it 'returns underscore-prefixed name' do
      expect(sut.sub(sub_target, sub_name)).to eq('dude_dev')
    end

    it 'uses target basename as default name' do
      expect(sut.sub('/some/path/code', nil)).to eq('dude_code')
    end

    it 'finds parent pub' do
      mock(Dude::Dudes::PubFinder).find_nearest_pub(sub_target) { parent_pub }

      sut.sub(sub_target, sub_name)
    end
  end
end
