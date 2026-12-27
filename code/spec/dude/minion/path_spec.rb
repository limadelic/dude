require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Path do
  include RR::DSL

  let(:disk) { Object.new }

  def free?(path, cwd = nil) = described_class.new(path, cwd, disk).free?

  context 'when the disk gives each path as it is' do
    before { stub(disk).realdirpath { |path| path } }

    it('refuses notes') { expect(free?('/x/notes.txt')).to be false }
    it('refuses a picture') { expect(free?('/x/pic.png')).to be false }
    it('refuses no path') { expect(free?(nil)).to be false }

    it 'refuses a picture of a skill' do
      expect(free?('/x/.claude/skills/s/pic.PNG')).to be false
    end

    %w[jpg jpeg gif webp].each do |type|
      it "refuses a #{type} of a skill" do
        expect(free?("/x/.claude/skills/pic.#{type}")).to be false
      end
    end

    it 'refuses an agent' do
      expect(free?('/x/.claude/agents/k.md')).to be false
    end

    it 'refuses the agent of a skill' do
      expect(free?('/x/.claude/skills/agents/k.md')).to be false
    end

    it 'allows a folder that ends in agents' do
      expect(free?('/x/.claude/plans/magents/a.md')).to be true
    end

    it('allows CLAUDE.md') { expect(free?('/x/CLAUDE.md')).to be true }
    it('allows a local') { expect(free?('/x/CLAUDE.local.md')).to be true }
    it('refuses MYCLAUDE.md') { expect(free?('/x/MYCLAUDE.md')).to be false }

    it 'allows the local of a dude' do
      expect(free?('/x/CLAUDE.local.reed.md')).to be true
    end

    it 'refuses CLAUDE.notes' do
      expect(free?('/x/CLAUDE.notes.md')).to be false
    end

    it('refuses CLAUDE.md.md') { expect(free?('/x/CLAUDE.md.md')).to be false }
    it('allows a plan') { expect(free?('/x/.claude/plans/a.md')).to be true }

    it 'allows a skill' do
      expect(free?('/x/.claude/skills/s/SKILL.md')).to be true
    end

    it 'allows a command' do
      expect(free?('/x/.claude/commands/c.md')).to be true
    end

    it 'allows a skill of a dude' do
      expect(free?('/w/silos/reed/.claude/skills/s/SKILL.md')).to be true
    end

    it 'refuses skills above .claude' do
      expect(free?('/w/skills/.claude/private.md')).to be false
    end

    it 'refuses dots out of the plans' do
      expect(free?('/x/.claude/plans/../../secret.txt')).to be false
    end

    it 'refuses dots out of the cwd' do
      expect(free?('../../secret.txt', '/x/.claude/plans')).to be false
    end

    it 'allows a skill from .claude' do
      expect(free?('skills/s/SKILL.md', '/x/.claude')).to be true
    end

    it 'refuses a skill from the work' do
      expect(free?('skills/s/SKILL.md', '/x/work')).to be false
    end
  end

  context 'when it is a link to a skill' do
    before { stub(disk).realdirpath('/x/s') { '/x/.claude/skills/s' } }

    it('is allowed') { expect(free?('/x/s')).to be true }
  end

  context 'when it is a CLAUDE.md that links to notes' do
    before { stub(disk).realdirpath('/x/CLAUDE.md') { '/x/notes.txt' } }

    it('is allowed') { expect(free?('/x/CLAUDE.md')).to be true }
  end

  context 'when its folder is missing' do
    before do
      stub(disk).realdirpath('/x/CLAUDE.md') { raise Errno::ENOENT }
      stub(disk).realdirpath('/x/notes.txt') { raise Errno::ENOENT }
    end

    it('allows CLAUDE.md') { expect(free?('/x/CLAUDE.md')).to be true }
    it('refuses notes') { expect(free?('/x/notes.txt')).to be false }
  end
end

describe Dude::Minion::Path, 'with the default disk' do
  include RR::DSL

  let(:sut) { described_class.new('/x/link') }

  before { mock(File).realdirpath('/x/link') { '/x/.claude/plans/a.md' } }

  it('allows the real path') { expect(sut.free?).to be true }
end
