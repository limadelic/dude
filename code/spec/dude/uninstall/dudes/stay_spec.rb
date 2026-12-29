require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

module Dude
  class Uninstall
    class Dudes
      describe Stay do
        let(:sut) { described_class.new(shape, jobs, git) }
        let(:shape) { Object.new }
        let(:jobs) { Object.new }
        let(:git) { Object.new }
        let(:rows) { { 'ann' => { 'id' => 's1' } } }
        let(:own) { nil }
        let(:runs) { nil }
        let(:tracked) { false }
        let(:reason) { sut.reason('ann', '/h/ann', rows) }

        before do
          stub(shape).reason('ann', '/h/ann', rows) { own }
          stub(jobs).reason('ann', '/h/ann', 's1') { runs }
          stub(git).tracked?('/h/ann') { tracked }
        end

        it('has no reason') { expect(reason).to be_nil }

        context 'when git tracks the home' do
          let(:tracked) { true }

          it 'says so' do
            expect(reason).to eq('git tracks it or cannot check it')
          end

          context 'when the dude runs too' do
            let(:runs) { 'runs now' }

            it('says that it runs') { expect(reason).to eq('runs now') }

            context 'when the home has the wrong shape too' do
              let(:own) { 'not a folder' }

              it('says the shape first') do
                expect(reason).to eq('not a folder')
              end
            end
          end
        end

        context 'with its own parts' do
          let(:sut) { described_class.new }
          let(:tracked) { true }

          before do
            stub(Shape).new { shape }
            stub(Jobs).new { jobs }
            stub(GitCheck).new { git }
          end

          it('asks git') { expect(reason).to start_with('git tracks it') }
        end
      end
    end
  end
end
