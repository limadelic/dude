require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/scratch'

module Dude
  module Dudes
    module Sleep
      describe Scratch do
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
        let(:tmp_notes) { "#{tmp}/notes.txt" }
        let(:draft) { "#{parked}/draft.md" }
        let(:draft_to) { "#{target}/draft.md" }
        let(:vault) { "#{parked}/vault" }
        let(:vault_to) { "#{target}/vault" }
        let(:link) { "#{parked}/latest" }
        let(:link_to) { "#{target}/latest" }
        let(:stat) { Object.new }

        before do
          stub(Env).home { home }
          stub(Env).fetch('DUDE_SCRATCH', '/tmp/dude/off') { base }
        end
        let(:sut) { described_class.new(job) }

        def entry(path, directory: false)
          node = Object.new
          stub(Files).lstat(path) { node }
          stub(node).directory? { directory }
        end

        def both_exist
          stub(Files).directory?(parked) { true }
          stub(Files).directory?(target) { true }
          stub(Files).writable?(parked) { true }
          stub(Files).writable?(target) { true }
        end

        describe '#park' do
          let(:result) { sut.park }
          let(:aside) { '/s/1a2b3c4d.1700000000' }

          before { stub(Clock).now { Time.at(1700000000) } }

          def filled_tmp
            stub(Files).directory?(tmp) { true }
            stub(Files).empty?(tmp) { false }
            mock(Files).mkdir_p(base, mode: 0o700)
          end

          context 'when there is no leftover' do
            before do
              filled_tmp
              stub(Files).directory?(parked) { false }
              mock(Files).mv(tmp, parked) { :moved }
            end

            it('moves only the tmp folder') { expect(result).to be(:moved) }
          end

          context 'when the leftover has names the job lacks' do
            before do
              filled_tmp
              mock(Files).directory?(parked) { true }.twice
              mock(Files).directory?(parked) { false }
              mock(Files).empty?(parked) { false }
              mock(Files).empty?(parked) { true }
              stub(Files).children(parked) { %w[notes.txt] }
              stub(Files).writable?(parked) { true }
              stub(Files).writable?(tmp) { true }
              stub(Files).exist?(tmp_notes) { false }
              entry(notes)
              mock(Files).rmdir(parked)
              mock(Files).mv(notes, tmp_notes).ordered
              mock(Files).mv(tmp, parked) { :moved }.ordered
            end

            it('moves the new names in first') { expect(result).to be(:moved) }
          end

          context 'when a leftover name is in the job tmp too' do
            before do
              filled_tmp
              stub(Files).directory?(parked) { true }
              stub(Files).empty?(parked) { false }
              stub(Files).children(parked) { %w[notes.txt] }
              stub(Files).writable?(parked) { true }
              stub(Files).writable?(tmp) { true }
              stub(Files).exist?(tmp_notes) { true }
              dont_allow(Files).mv(notes, tmp_notes)
              mock(Files).mv(parked, aside).ordered
              mock(Files).mv(tmp, parked) { :moved }.ordered
            end

            it('moves the leftover aside first') do
              expect(result).to be(:moved)
            end
          end

          context 'when the leftover is empty' do
            before do
              filled_tmp
              stub(Files).directory?(parked) { true }
              stub(Files).empty?(parked) { true }
              mock(Files).mv(parked, aside).ordered
              mock(Files).mv(tmp, parked) { :moved }.ordered
            end

            it('moves the empty leftover aside too') do
              expect(result).to be(:moved)
            end
          end

          context 'when the restore is refused' do
            before do
              filled_tmp
              stub(Files).directory?(parked) { true }
              stub(Files).empty?(parked) { false }
              stub(Files).writable?(parked) { false }
              mock(Files).mv(parked, aside).ordered
              mock(Files).mv(tmp, parked) { :moved }.ordered
            end

            it('moves the leftover aside anyway') do
              expect(result).to be(:moved)
            end
          end

          context 'when the tmp folder is empty and there is no leftover' do
            before do
              stub(Files).directory?(tmp) { true }
              stub(Files).empty?(tmp) { true }
              stub(Files).directory?(parked) { false }
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
            end

            it('moves nothing from an empty tmp') { expect(result).to be_nil }
          end

          context 'when the tmp folder is empty and a leftover is there' do
            before do
              stub(Files).directory?(tmp) { true }
              stub(Files).empty?(tmp) { true }
              stub(Files).directory?(parked) { true }
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
            end

            it('moves nothing') { expect(result).to be_nil }
          end

          context 'when the move aside fails' do
            before do
              filled_tmp
              stub(Files).directory?(parked) { true }
              stub(Files).empty?(parked) { true }
              mock(Files).mv(parked, aside) { raise Files::Refused }
              dont_allow(Files).mv(tmp, parked)
            end

            it('raises the error') do
              expect { result }.to raise_error(Files::Refused)
            end
          end

          context 'when there is no tmp folder' do
            before do
              stub(Files).directory?(tmp) { false }
              dont_allow(Files).empty?
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
            end

            it('moves nothing with no tmp') { expect(result).to be_nil }
          end
        end

        describe '#restore' do
          let(:result) { sut.restore(next_job) }

          context 'when neither the base nor the old place is there' do
            before do
              stub(Files).directory?(parked) { false }
              stub(Files).directory?(old) { false }
              dont_allow(Files).mv
            end

            it('does nothing with no folder') { expect(result).to be_nil }
          end

          context 'when only the old place is there' do
            before do
              stub(Files).directory?(parked) { false }
              stub(Files).directory?(old) { true }
              stub(Files).directory?(target) { false }
              mock(Files).mv(old, target) { :moved }
            end

            it('moves the old place to the job') do
              expect(result).to be(:moved)
            end
          end

          context 'when the base has the scratch and the job is put away' do
            before do
              stub(Files).directory?(parked) { true }
              stub(Files).directory?(target) { false }
              mock(Files).mv(parked, target)
              dont_allow(Files).mv("#{base}/#{job}.job", anything)
            end

            it('moves only the scratch back to the job') { result }
          end

          context 'when the base and the old place are both there' do
            before do
              stub(Files).directory?(parked) { true }
              stub(Files).directory?(target) { false }
              dont_allow(Files).directory?(old)
              mock(Files).mv(parked, target) { :moved }
            end

            it('moves the base folder first') { expect(result).to be(:moved) }
          end

          context 'when an entry clashes with the new job' do
            before do
              both_exist
              stub(Files).children(parked) { %w[draft.md notes.txt] }
              stub(Files).exist?(draft_to) { true }
              stub(Files).exist?(notes_to) { false }
              entry(notes)
              mock(Files).mv(notes, notes_to) { :moved }
              dont_allow(Files).mv(draft, draft_to)
              stub(Files).empty?(parked) { false }
              dont_allow(Files).rmdir
            end

            it('keeps the clash in the off folder') { expect(result).to be_nil }
          end

          context 'when nothing clashes with the new job' do
            before do
              both_exist
              stub(Files).children(parked) { %w[notes.txt] }
              stub(Files).exist?(notes_to) { false }
              entry(notes)
              mock(Files).mv(notes, notes_to) { :moved }
              stub(Files).empty?(parked) { true }
              mock(Files).rmdir(parked) { :removed }
            end

            it('removes the empty off folder') do
              expect(result).to be(:removed)
            end
          end

          context 'when an entry is a locked folder' do
            before do
              both_exist
              stub(Files).children(parked) { %w[vault] }
              stub(Files).exist?(vault_to) { false }
              entry(vault, directory: true)
              stub(Files).writable?(vault) { false }
              stub(Files).stat(vault) { stat }
              stub(stat).mode { 0o40555 }
              mock(Files).chmod(0o700, vault).ordered
              mock(Files).mv(vault, vault_to).ordered { raise Files::Refused }
              mock(Files).chmod(0o555, vault).ordered
              stub(Files).empty?(parked) { false }
            end

            it('gives the locked folder its mode back') do
              expect(result).to be_nil
            end
          end

          context 'when an entry is a locked folder and the move lands' do
            before do
              both_exist
              stub(Files).children(parked) { %w[vault] }
              mock(Files).exist?(vault_to) { false }.ordered
              entry(vault, directory: true)
              stub(Files).writable?(vault) { false }
              stub(Files).stat(vault) { stat }
              stub(stat).mode { 0o40555 }
              mock(Files).chmod(0o700, vault).ordered
              mock(Files).mv(vault, vault_to).ordered
              mock(Files).exist?(vault_to) { true }.ordered
              mock(Files).chmod(0o555, vault_to).ordered
              stub(Files).empty?(parked) { false }
            end

            it('gives the moved folder its mode back') do
              expect(result).to be_nil
            end
          end

          context 'when an entry is a writable folder' do
            before do
              both_exist
              stub(Files).children(parked) { %w[vault] }
              stub(Files).exist?(vault_to) { false }
              entry(vault, directory: true)
              stub(Files).writable?(vault) { true }
              dont_allow(Files).chmod
              mock(Files).mv(vault, vault_to) { :moved }
              stub(Files).empty?(parked) { false }
            end

            it('moves a writable folder as it is') { expect(result).to be_nil }
          end

          context 'when an entry is a link to nothing' do
            before do
              both_exist
              stub(Files).children(parked) { %w[latest] }
              stub(Files).exist?(link_to) { false }
              entry(link)
              mock(Files).mv(link, link_to) { :moved }
              stub(Files).empty?(parked) { true }
              mock(Files).rmdir(parked)
            end

            it('moves the link in') { expect(result).to be_nil }
          end

          context 'when the new job has no tmp folder and the move fails' do
            before do
              stub(Files).directory?(parked) { true }
              stub(Files).directory?(target) { false }
              mock(Files).mv(parked, target) { raise Files::Refused }
            end

            it('gives nil when the move fails') { expect(result).to eq nil }
          end

          context 'when the off folder is read-only' do
            before do
              both_exist
              stub(Files).writable?(parked) { false }
              dont_allow(Files).mv
            end

            it('gives nil when the folder is read-only') do
              expect(result).to eq nil
            end
          end
        end

        describe 'the base' do
          let(:base) { '/tmp/dude/off' }

          before do
            mock(Env).fetch('DUDE_SCRATCH', '/tmp/dude/off') { '/tmp/dude/off' }
            stub(Files).directory?(tmp) { true }
            stub(Files).empty?(tmp) { false }
            stub(Files).directory?('/tmp/dude/off/1a2b3c4d') { false }
            mock(Files).mkdir_p('/tmp/dude/off', mode: 0o700)
            mock(Files).mv(tmp, '/tmp/dude/off/1a2b3c4d') { :moved }
          end

          it('parks in the DUDE_SCRATCH default') do
            expect(sut.park).to be(:moved)
          end
        end

        describe 'the defaults' do
          context 'with the default home' do
            let(:sut) { described_class.new(job) }

            before do
              mock(Env).home { home }
              stub(Files).directory?(parked) { false }
              stub(Files).directory?(old) { false }
            end

            it('reads the home folder') do
              expect(sut.restore(next_job)).to be_nil
            end
          end

          context 'with the default files' do
            let(:sut) { described_class.new(job) }

            before do
              stub(Files).directory?(parked) { false }
              stub(Files).directory?(old) { false }
            end

            it('checks both folders') do
              expect(sut.restore(next_job)).to be_nil
            end
          end

          context 'with the default empty check' do
            let(:sut) { described_class.new(job) }

            before do
              stub(Files).directory?(tmp) { true }
              mock(Files).empty?(tmp) { true }
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
            end

            it('asks the tmp folder if it is empty') do
              expect(sut.park).to be_nil
            end
          end

          context 'with the default mover' do
            let(:sut) { described_class.new(job) }

            before do
              stub(Files).directory?(tmp) { true }
              mock(Files).empty?(tmp) { false }
              stub(Files).directory?(parked) { false }
              mock(Files).mkdir_p(base, mode: 0o700)
              mock(Files).mv(tmp, parked) { :moved }
            end

            it('moves with the file tools') { expect(sut.park).to be(:moved) }
          end
        end

        describe 'the path words' do
          context 'with the tmp path' do
            let(:sut) { described_class.new(job) }

            before { mock(Files).directory?(tmp) { false } }

            it('reads the whole tmp path') { expect(sut.park).to be_nil }
          end

          context 'with the scratch path' do
            let(:sut) { described_class.new(job) }

            before do
              stub(Files).empty?(tmp) { false }
              stub(Files).directory?(parked) { false }
              mock(Files).directory?(tmp) { true }
              mock(Files).mkdir_p(base, mode: 0o700)
              mock(Files).mv(tmp, parked) { :moved }
            end

            it('moves to the whole scratch path') do
              expect(sut.park).to be(:moved)
            end
          end
        end

        describe '#shelve' do
          let(:dir) { '/h/.claude/jobs/1a2b3c4d' }
          let(:rest) { '/s/1a2b3c4d.job' }

          before do
            stub(Clock).now { Time.at(1700000000) }
            stub(Files).mkdir_p(base, mode: 0o700)
            stub(Files).directory?(tmp) { false }
          end

          context 'when the rest name is free' do
            before do
              stub(Files).exist?(rest) { false }
              mock(Files).mv(dir, rest)
            end

            it('moves the job folder to the rest name') { sut.shelve(dir) }
          end

          context 'when the rest name is taken' do
            before do
              stub(Files).exist?(rest) { true }
              mock(Files).mv(dir, "#{rest}.1700000000")
            end

            it('stamps a new name when taken') { sut.shelve(dir) }
          end
        end
      end
    end
  end
end
