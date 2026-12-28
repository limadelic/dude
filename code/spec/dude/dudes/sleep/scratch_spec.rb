require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/scratch'

describe Dude::Dudes::Sleep::Scratch do
  include RR::DSL

  let(:home) { '/h' }
  let(:base) { '/s' }
  let(:job) { '1a2b3c4d' }
  let(:next_job) { '5e6f7a8b' }
  let(:tmp) { '/h/.claude/jobs/1a2b3c4d/tmp' }
  let(:parked) { '/s/1a2b3c4d' }
  let(:old) { '/h/.claude/dude/off/1a2b3c4d' }
  let(:target) { '/h/.claude/jobs/5e6f7a8b/tmp' }
  let(:notes) { "#{parked}/notes.txt" }
  let(:notes_to) { "#{target}/notes.txt" }
  let(:draft) { "#{parked}/draft.md" }
  let(:draft_to) { "#{target}/draft.md" }
  let(:vault) { "#{parked}/vault" }
  let(:vault_to) { "#{target}/vault" }
  let(:link) { "#{parked}/latest" }
  let(:link_to) { "#{target}/latest" }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:tools) { Object.new }
  let(:stat) { Object.new }
  let(:sut) { described_class.new(job, home:, base:, files:, dirs:, tools:) }

  before do
    stub(files).join(home, '.claude', 'jobs', job, 'tmp') { tmp }
    stub(files).join(base, job) { parked }
    stub(files).join(home, '.claude', 'dude', 'off', job) { old }
    stub(files).join(home, '.claude', 'jobs', next_job, 'tmp') { target }
  end

  def entry(path, directory: false)
    node = Object.new
    stub(files).lstat(path) { node }
    stub(node).directory? { directory }
  end

  def both_exist
    stub(files).directory?(parked) { true }
    stub(files).directory?(target) { true }
    stub(files).writable?(parked) { true }
    stub(files).writable?(target) { true }
  end

  describe '#park' do
    let(:result) { sut.park }
    let(:aside) { '/s/1a2b3c4d.1700000000' }

    before { stub(clock).now { Time.at(1700000000) } }
    before { stub(files).join(base, '1a2b3c4d.1700000000') { aside } }

    def filled_tmp
      stub(files).directory?(tmp) { true }
      stub(dirs).empty?(tmp) { false }
      mock(tools).mkdir_p(base, mode: 0o700)
    end

    context 'when there is no leftover' do
      before do
        filled_tmp
        stub(files).directory?(parked) { false }
        mock(tools).mv(tmp, parked) { :moved }
      end

      it('moves only the tmp folder') { expect(result).to be(:moved) }
    end

    context 'when the leftover has names the job lacks' do
      before do
        filled_tmp
        mock(files).directory?(parked) { true }.twice
        mock(files).directory?(parked) { false }
        mock(dirs).empty?(parked) { false }
        mock(dirs).empty?(parked) { true }
        stub(dirs).children(parked) { %w[notes.txt] }
        stub(files).writable?(parked) { true }
        stub(files).writable?(tmp) { true }
        stub(files).join(parked, 'notes.txt') { notes }
        stub(files).join(tmp, 'notes.txt') { notes_to }
        stub(files).exist?(notes_to) { false }
        entry(notes)
        mock(dirs).rmdir(parked)
        mock(tools).mv(notes, notes_to).ordered
        mock(tools).mv(tmp, parked) { :moved }.ordered
      end

      it('moves the new names in first') { expect(result).to be(:moved) }
    end

    context 'when a leftover name is in the job tmp too' do
      before do
        filled_tmp
        stub(files).directory?(parked) { true }
        stub(dirs).empty?(parked) { false }
        stub(dirs).children(parked) { %w[notes.txt] }
        stub(files).writable?(parked) { true }
        stub(files).writable?(tmp) { true }
        stub(files).join(tmp, 'notes.txt') { notes_to }
        stub(files).exist?(notes_to) { true }
        dont_allow(tools).mv(notes, notes_to)
        mock(tools).mv(parked, aside).ordered
        mock(tools).mv(tmp, parked) { :moved }.ordered
      end

      it('moves the leftover aside first') { expect(result).to be(:moved) }
    end

    context 'when the leftover is empty' do
      before do
        filled_tmp
        stub(files).directory?(parked) { true }
        stub(dirs).empty?(parked) { true }
        mock(tools).mv(parked, aside).ordered
        mock(tools).mv(tmp, parked) { :moved }.ordered
      end

      it('moves the empty leftover aside too') { expect(result).to be(:moved) }
    end

    context 'when the restore is refused' do
      before do
        filled_tmp
        stub(files).directory?(parked) { true }
        stub(dirs).empty?(parked) { false }
        stub(files).writable?(parked) { false }
        mock(tools).mv(parked, aside).ordered
        mock(tools).mv(tmp, parked) { :moved }.ordered
      end

      it('moves the leftover aside anyway') { expect(result).to be(:moved) }
    end

    context 'when the tmp folder is empty and there is no leftover' do
      before do
        stub(files).directory?(tmp) { true }
        stub(dirs).empty?(tmp) { true }
        stub(files).directory?(parked) { false }
        dont_allow(tools).mkdir_p
        dont_allow(tools).mv
      end

      it('moves nothing from an empty tmp') { expect(result).to be_nil }
    end

    context 'when the tmp folder is empty and a leftover is there' do
      before do
        stub(files).directory?(tmp) { true }
        stub(dirs).empty?(tmp) { true }
        stub(files).directory?(parked) { true }
        dont_allow(tools).mkdir_p
        dont_allow(tools).mv
      end

      it('moves nothing') { expect(result).to be_nil }
    end

    context 'when the move aside fails' do
      before do
        filled_tmp
        stub(files).directory?(parked) { true }
        stub(dirs).empty?(parked) { true }
        mock(tools).mv(parked, aside) { raise Errno::EACCES }
        dont_allow(tools).mv(tmp, parked)
      end

      it('raises the error') { expect { result }.to raise_error(Errno::EACCES) }
    end

    context 'when there is no tmp folder' do
      before do
        stub(files).directory?(tmp) { false }
        dont_allow(dirs).empty?
        dont_allow(tools).mkdir_p
        dont_allow(tools).mv
      end

      it('moves nothing with no tmp') { expect(result).to be_nil }
    end
  end

  describe '#restore' do
    let(:result) { sut.restore(next_job) }

    context 'when neither the base nor the old place is there' do
      before do
        stub(files).directory?(parked) { false }
        stub(files).directory?(old) { false }
        dont_allow(tools).mv
      end

      it('does nothing with no folder') { expect(result).to be_nil }
    end

    context 'when only the old place is there' do
      before do
        stub(files).directory?(parked) { false }
        stub(files).directory?(old) { true }
        stub(files).directory?(target) { false }
        mock(tools).mv(old, target) { :moved }
      end

      it('moves the old place to the job') { expect(result).to be(:moved) }
    end

    context 'when the base and the old place are both there' do
      before do
        stub(files).directory?(parked) { true }
        stub(files).directory?(target) { false }
        dont_allow(files).directory?(old)
        mock(tools).mv(parked, target) { :moved }
      end

      it('moves the base folder first') { expect(result).to be(:moved) }
    end

    context 'when an entry clashes with the new job' do
      before do
        both_exist
        stub(dirs).children(parked) { %w[draft.md notes.txt] }
        stub(files).join(target, 'draft.md') { draft_to }
        stub(files).join(target, 'notes.txt') { notes_to }
        stub(files).join(parked, 'notes.txt') { notes }
        stub(files).exist?(draft_to) { true }
        stub(files).exist?(notes_to) { false }
        entry(notes)
        mock(tools).mv(notes, notes_to) { :moved }
        dont_allow(tools).mv(draft, draft_to)
        stub(dirs).empty?(parked) { false }
        dont_allow(dirs).rmdir
      end

      it('keeps the clash in the off folder') { expect(result).to be_nil }
    end

    context 'when nothing clashes with the new job' do
      before do
        both_exist
        stub(dirs).children(parked) { %w[notes.txt] }
        stub(files).join(target, 'notes.txt') { notes_to }
        stub(files).join(parked, 'notes.txt') { notes }
        stub(files).exist?(notes_to) { false }
        entry(notes)
        mock(tools).mv(notes, notes_to) { :moved }
        stub(dirs).empty?(parked) { true }
        mock(dirs).rmdir(parked) { :removed }
      end

      it('removes the empty off folder') { expect(result).to be(:removed) }
    end

    context 'when an entry is a locked folder' do
      before do
        both_exist
        stub(dirs).children(parked) { %w[vault] }
        stub(files).join(parked, 'vault') { vault }
        stub(files).join(target, 'vault') { vault_to }
        stub(files).exist?(vault_to) { false }
        entry(vault, directory: true)
        stub(files).writable?(vault) { false }
        stub(files).stat(vault) { stat }
        stub(stat).mode { 0o40555 }
        mock(files).chmod(0o700, vault).ordered
        mock(tools).mv(vault, vault_to).ordered { raise Errno::EACCES }
        mock(files).chmod(0o555, vault).ordered
        stub(dirs).empty?(parked) { false }
      end

      it('gives the locked folder its mode back') { expect(result).to be_nil }
    end

    context 'when an entry is a locked folder and the move lands' do
      before do
        both_exist
        stub(dirs).children(parked) { %w[vault] }
        stub(files).join(parked, 'vault') { vault }
        stub(files).join(target, 'vault') { vault_to }
        mock(files).exist?(vault_to) { false }.ordered
        entry(vault, directory: true)
        stub(files).writable?(vault) { false }
        stub(files).stat(vault) { stat }
        stub(stat).mode { 0o40555 }
        mock(files).chmod(0o700, vault).ordered
        mock(tools).mv(vault, vault_to).ordered
        mock(files).exist?(vault_to) { true }.ordered
        mock(files).chmod(0o555, vault_to).ordered
        stub(dirs).empty?(parked) { false }
      end

      it('gives the moved folder its mode back') { expect(result).to be_nil }
    end

    context 'when an entry is a writable folder' do
      before do
        both_exist
        stub(dirs).children(parked) { %w[vault] }
        stub(files).join(parked, 'vault') { vault }
        stub(files).join(target, 'vault') { vault_to }
        stub(files).exist?(vault_to) { false }
        entry(vault, directory: true)
        stub(files).writable?(vault) { true }
        dont_allow(files).chmod
        mock(tools).mv(vault, vault_to) { :moved }
        stub(dirs).empty?(parked) { false }
      end

      it('moves a writable folder as it is') { expect(result).to be_nil }
    end

    context 'when an entry is a link to nothing' do
      before do
        both_exist
        stub(dirs).children(parked) { %w[latest] }
        stub(files).join(parked, 'latest') { link }
        stub(files).join(target, 'latest') { link_to }
        stub(files).exist?(link_to) { false }
        entry(link)
        mock(tools).mv(link, link_to) { :moved }
        stub(dirs).empty?(parked) { true }
        mock(dirs).rmdir(parked)
      end

      it('moves the link in') { expect(result).to be_nil }
    end

    context 'when the new job has no tmp folder and the move fails' do
      before do
        stub(files).directory?(parked) { true }
        stub(files).directory?(target) { false }
        mock(tools).mv(parked, target) { raise Errno::EACCES }
      end

      it('gives nil when the move fails') { expect(result).to eq nil }
    end

    context 'when the off folder is read-only' do
      before do
        both_exist
        stub(files).writable?(parked) { false }
        dont_allow(tools).mv
      end

      it('gives nil when the folder is read-only') { expect(result).to eq nil }
    end
  end

  describe 'the base' do
    let(:sut) { described_class.new(job, home:, files:, dirs:, tools:) }

    before do
      mock(ENV).fetch('DUDE_SCRATCH', '/tmp/dude/off') { '/tmp/dude/off' }
      stub(files).directory?(tmp) { true }
      stub(dirs).empty?(tmp) { false }
      stub(files).join('/tmp/dude/off', job) { '/tmp/dude/off/1a2b3c4d' }
      stub(files).directory?('/tmp/dude/off/1a2b3c4d') { false }
      mock(tools).mkdir_p('/tmp/dude/off', mode: 0o700)
      mock(tools).mv(tmp, '/tmp/dude/off/1a2b3c4d') { :moved }
    end

    it('parks in the DUDE_SCRATCH default') { expect(sut.park).to be(:moved) }
  end

  describe 'the defaults' do
    context 'with the default home' do
      let(:sut) { described_class.new(job, base:, files:, dirs:, tools:) }

      before do
        mock(Dir).home { home }
        stub(files).directory?(parked) { false }
        stub(files).directory?(old) { false }
      end

      it('reads the home folder') { expect(sut.restore(next_job)).to be_nil }
    end

    context 'with the default files' do
      let(:sut) { described_class.new(job, home:, base:, dirs:, tools:) }

      before do
        stub(File).directory?(parked) { false }
        stub(File).directory?(old) { false }
      end

      it('checks both folders') { expect(sut.restore(next_job)).to be_nil }
    end

    context 'with the default dirs' do
      let(:sut) { described_class.new(job, home:, base:, files:, tools:) }

      before do
        stub(files).directory?(tmp) { true }
        mock(Dir).empty?(tmp) { true }
        dont_allow(tools).mkdir_p
        dont_allow(tools).mv
      end

      it('asks the tmp folder if it is empty') { expect(sut.park).to be_nil }
    end

    context 'with the default tools' do
      let(:sut) { described_class.new(job, home:, base:, files:, dirs:) }

      before do
        stub(files).directory?(tmp) { true }
        stub(dirs).empty?(tmp) { false }
        stub(files).directory?(parked) { false }
        mock(FileUtils).mkdir_p(base, mode: 0o700)
        mock(FileUtils).mv(tmp, parked) { :moved }
      end

      it('moves with the file tools') { expect(sut.park).to be(:moved) }
    end
  end

  describe 'the path words' do
    context 'with the tmp path' do
      let(:sut) { described_class.new(job, home:, dirs:, tools:) }

      before { mock(File).directory?(tmp) { false } }

      it('reads the whole tmp path') { expect(sut.park).to be_nil }
    end

    context 'with the scratch path' do
      let(:sut) { described_class.new(job, home:, base:, dirs:, tools:) }

      before do
        stub(dirs).empty?(tmp) { false }
        stub(File).directory?(parked) { false }
        mock(File).directory?(tmp) { true }
        mock(tools).mkdir_p(base, mode: 0o700)
        mock(tools).mv(tmp, parked) { :moved }
      end

      it('moves to the whole scratch path') { expect(sut.park).to be(:moved) }
    end
  end
end
