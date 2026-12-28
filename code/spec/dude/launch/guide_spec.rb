require_relative '../../spec_helper'
require 'dude/launch/guide'

module Dude
  module Launch
    describe Guide do
      let(:program) { Object.new }
      let(:run) { expect { described_class.new(program).run } }

      context 'when xvcd is there' do
        let(:failed) do
          an_object_having_attributes(class: SystemExit, status: 3)
        end

        before do
          mock(program).find('xvcd') { '/bowling/xvcd' }
          mock(program).run('/bowling/xvcd') { code }
        end

        context 'when it ends well' do
          let(:code) { 0 }

          it('ends well too') { run.not_to raise_error }
        end

        context 'when it fails' do
          let(:code) { 3 }

          it('ends with its status') { run.to raise_error(failed) }
        end
      end

      context 'when there is no xvcd' do
        let(:missing) { 'no xvcd, run gem install xvcd' }

        before { stub(program).find { nil } }

        it('ends with 1') { run.to raise_error(having_attributes(status: 1)) }

        it('says what to install') do
          run.to raise_error(Refusal, missing)
        end
      end
    end
  end
end
