require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Path do
  include RR::DSL

  let(:disk) { Object.new }

  def free?(path, cwd = nil) = described_class.new(path, cwd, disk).free?

  context 'when the disk gives each path as it is' do
    before { stub(disk).realdirpath(anything) { |path| path } }

    {
      'refuses notes' => ['/x/notes.txt', false],
      'refuses a picture' => ['/x/pic.png', false],
      'refuses no path' => [nil, false],
      'refuses a picture of a skill' => ['/x/.claude/skills/pic.PNG', false],
      'refuses a jpg of a skill' => ['/x/.claude/skills/pic.jpg', false],
      'refuses a jpeg of a skill' => ['/x/.claude/skills/pic.jpeg', false],
      'refuses a gif of a skill' => ['/x/.claude/skills/pic.gif', false],
      'refuses a webp of a skill' => ['/x/.claude/skills/pic.webp', false],
      'refuses an agent' => ['/x/.claude/agents/k.md', false],
      'refuses the agent of a skill' => ['/.claude/skills/agents/k.md', false],
      'allows a magents folder' => ['/x/.claude/plans/magents/a.md', true],
      'allows CLAUDE.md' => ['/x/CLAUDE.md', true],
      'allows a local' => ['/x/CLAUDE.local.md', true],
      'refuses MYCLAUDE.md' => ['/x/MYCLAUDE.md', false],
      'allows the local of a dude' => ['/x/CLAUDE.local.reed.md', true],
      'refuses CLAUDE.notes' => ['/x/CLAUDE.notes.md', false],
      'refuses CLAUDE.md.md' => ['/x/CLAUDE.md.md', false],
      'allows a plan' => ['/x/.claude/plans/a.md', true],
      'allows a skill' => ['/x/.claude/skills/s/SKILL.md', true],
      'allows a command' => ['/x/.claude/commands/c.md', true],
      'allows a dude skill' => ['/w/silos/d/.claude/skills/s/SKILL.md', true],
      'refuses skills above .claude' => ['/w/skills/.claude/p.md', false],
      'refuses dots out of plans' => ['/x/.claude/plans/../../s.txt', false],
      'refuses dots from cwd' => ['../../s.txt', '/x/.claude/plans', false],
      'allows a skill from .claude' => ['skills/SKILL.md', '/x/.claude', true],
      'refuses a skill from work' => ['skills/s/SKILL.md', '/x/work', false]
    }.each do |name, (path, *cwd, wanted)|
      it(name) { expect(free?(path, *cwd)).to be wanted }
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
