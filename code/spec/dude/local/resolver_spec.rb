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

  before do
    stub(Dude::Local::Session).new('sid', claude) { session }
    stub(session).name { name }
    stub(File).realpath(home) { home }
    stub(File).exist?(root) { !root_text.nil? }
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
