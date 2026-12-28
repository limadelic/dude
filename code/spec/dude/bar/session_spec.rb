require_relative '../../spec_helper'
require 'dude/bar'

module Dude
  class Bar
    describe Session do
      let(:targets) { Object.new }
      let(:registry) { Object.new }
      let(:loader) { Object.new }
      let(:sut) { described_class.new(targets: targets) }

      context 'in a session' do
        before do
          stub(env)['CLAUDE_CODE_SESSION_ID'] { 'sid' }
          dont_allow(targets).new
        end

        it('has its id') { expect(sut.id).to eq 'sid' }
        it('is this session') { expect(sut.who).to eq 'this session' }
      end

      context 'in a plain shell' do
        let(:found) { Object.new }
        let(:dudes) { %w[dude lark].map { target(_1) } }

        before { stub(env)['CLAUDE_CODE_SESSION_ID'] { nil } }

        def target(name)
          Object.new.tap { stub(_1).id { "#{name}-sid" } }
        end

        it('is dude') { expect(sut.who).to eq 'dude' }

        context 'with the id of a name' do
          before do
            mock(Helpers).registry { loader }
            mock(loader).loaded { registry }
            mock(targets)
              .new(['@', 'lark'], registry, takeover: false) do
                found
              end
            stub(found).call { [target('lark')] }
          end

          it('has the id of lark') { expect(sut.of('lark')).to eq 'lark-sid' }
        end

        context 'with a look for dude that takes no removed one over' do
          before do
            dont_allow(Dudes).aside
            mock(Helpers).registry { loader }
            mock(loader).loaded { registry }
            mock(targets)
              .new(%w[@ dude], registry, takeover: false) { found }
            stub(found).call { dudes }
          end

          it('has the id of dude, not of lark') do
            expect(sut.id).to eq 'dude-sid'
          end

          context 'when there is none' do
            let(:dudes) { [] }

            it('has no id') { expect(sut.id).to be_nil }
          end
        end

        context 'with the default targets' do
          let(:sut) { described_class.new }

          before do
            mock(Helpers).registry { loader }
            mock(loader).loaded { registry }
            mock(Helpers).the_targets { targets }
            mock(targets)
              .new(%w[@ dude], registry, takeover: false) { found }
            stub(found).call { dudes }
          end

          it('has the id of dude') { expect(sut.id).to eq 'dude-sid' }
        end
      end
    end
  end
end
