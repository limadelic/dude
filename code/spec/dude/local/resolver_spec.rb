require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/resolver'

describe Dude::Local::Resolver do
  include RR::DSL

  let(:sut) { described_class.new(input, claude) }
  let(:input) { { 'session_id' => 'sid', 'cwd' => home } }
  let(:claude) { '/fixture/.claude' }
  let(:home) { '/fixture/silo' }
  let(:root) { "#{home}/CLAUDE.local.md" }
  let(:root_text) { nil }
  let(:name) { 'silo' }
  let(:session) { Object.new }
  let(:idol_file) { "#{home}/.claude/silos/silo/CLAUDE.local.md" }
  let(:idol_exists) { false }
  let(:don_name) { nil }
  let(:dom_don) { Object.new }

  before do
    stub(Dude::Local::Session).new('sid', claude) { session }
    stub(session).name { name }
    stub(Dude::Dom::Don).new(home) { dom_don }
    stub(dom_don).name { don_name }
    stub(File).realpath(home) { home }
    stub(File).exist?(root) { !root_text.nil? }
    stub(File).exist?(idol_file) { idol_exists }
    stub(File).read(root) { root_text }
  end

  describe '#path' do
    it 'takes the root local of the home' do
      expect(sut.path).to eq(root)
    end

    context 'when the session has no name' do
      let(:name) { nil }

      it 'takes the root local of the home' do
        expect(sut.path).to eq(root)
      end
    end

    context 'when the root local indexes the session name' do
      let(:name) { 'nag' }
      let(:root_text) { "# Locals\n\n- nag: /fixture/nag/CLAUDE.local.md\n" }

      it 'takes the indexed local' do
        expect(sut.path).to eq('/fixture/nag/CLAUDE.local.md')
      end
    end

    context 'when the session is the don of its home' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'rec' }
      let(:don_name) { 'rec' }

      it 'takes the don local under the home' do
        expect(sut.path).to eq('/fixture/rec/CLAUDE.local.don.md')
      end

      context 'when the root local indexes the don' do
        let(:root_text) { "# Locals\n\n- don: ops/CLAUDE.local.md\n" }

        it 'takes the indexed don local' do
          expect(sut.path).to eq('/fixture/rec/ops/CLAUDE.local.md')
        end
      end

      context 'when the root local indexes the full name' do
        let(:root_text) do
          "# Locals\n\n- rec: full/CLAUDE.local.md\n" \
            "- don: ops/CLAUDE.local.md\n"
        end

        it 'takes the full name row' do
          expect(sut.path).to eq('/fixture/rec/full/CLAUDE.local.md')
        end
      end
    end

    context 'when the session is a silo that is the don of its home' do
      let(:name) { 'silo' }
      let(:don_name) { 'silo' }

      it 'takes the don local under the home' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.don.md")
      end
    end

    context 'when the name is an idol with a local' do
      let(:name) { 'dude.kent' }
      let(:idol_file) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }
      let(:idol_exists) { true }

      it 'takes the idol local under the home' do
        expect(sut.path).to eq(idol_file)
      end
    end

    context 'when the name is an idol without a local' do
      let(:name) { 'dude.kent' }
      let(:idol_file) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }

      it 'takes the root local of the home' do
        expect(sut.path).to eq(root)
      end
    end

    context 'when the plain name has a local under its silo' do
      let(:name) { 'sonos' }
      let(:idol_file) { "#{home}/.claude/silos/sonos/CLAUDE.local.md" }
      let(:idol_exists) { true }

      it 'takes the local under the silo' do
        expect(sut.path).to eq(idol_file)
      end
    end

    context 'when the name is a fork of an idol' do
      let(:name) { 'rec.kent ⑂ fandango' }
      let(:root_text) { "# Locals\n\n- fandango: x\n" }
      let(:kent_fork) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

      it 'takes the fork local under the idol silo' do
        expect(sut.path).to eq(kent_fork)
      end
    end

    context 'when a plain fork is indexed' do
      let(:name) { 'rec ⑂ fandango' }
      let(:root_text) { "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n" }

      it 'takes the indexed local' do
        expect(sut.path).to eq("#{home}/fandango/CLAUDE.local.md")
      end
    end

    context 'when the name has a fork' do
      let(:name) { 'silo ⑂ zim' }

      it 'takes the fork local in the home' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
      end

      context 'when the root local indexes the fork' do
        let(:root_text) { "# Locals\n\n- zim: zim/CLAUDE.local.md\n" }

        it 'takes the indexed local, resolved against the home' do
          expect(sut.path).to eq("#{home}/zim/CLAUDE.local.md")
        end
      end

      context 'when the index lists another fork' do
        let(:root_text) { "# Locals\n\n- ash: ash/CLAUDE.local.md\n" }

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the fork is listed outside the Locals heading' do
        let(:root_text) { "# Other\n\n- zim: zim/CLAUDE.local.md\n" }

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the index is cut by a second level heading' do
        let(:root_text) do
          "# Locals\n\n- ash: ash/CLAUDE.local.md\n\n" \
            "## Notes\n\n- zim: zim/CLAUDE.local.md\n"
        end

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the index key has a regex character' do
        let(:name) { 'silo ⑂ a.b' }
        let(:root_text) do
          "# Locals\n\n- aXb: wrong/CLAUDE.local.md\n" \
            "- a.b: right/CLAUDE.local.md\n"
        end

        it 'takes the row with the same key' do
          expect(sut.path).to eq("#{home}/right/CLAUDE.local.md")
        end
      end

      context 'when the index has the full fork name' do
        let(:root_text) { "# Locals\n\n- silo ⑂ zim: full/CLAUDE.local.md\n" }

        it 'takes the full name row' do
          expect(sut.path).to eq("#{home}/full/CLAUDE.local.md")
        end
      end

      context 'when the fork is listed under a heading after Locals' do
        let(:root_text) do
          "# Locals\n\n- ash: ash/CLAUDE.local.md\n\n" \
            "# Other\n\n- zim: zim/CLAUDE.local.md\n"
        end

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end
    end
  end
end
