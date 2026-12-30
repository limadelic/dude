require_relative '../../../spec_helper'
require 'dude/start/uninstall/steps'

module Dude
  module Start
    describe Uninstall::Steps do
      let(:cleanup) { Object.new }
      let(:dudes) { Object.new }
      let(:rest) { Object.new }
      let(:record) { false }
      let(:notes) { ['old'] }
      let(:so_far) { %w[old settings parked bars state] }
      let(:live) { satisfy { _1.equal?(notes) && _1 == %w[old settings] } }
      let(:run) { described_class.new('/h', '/d').run('/f', notes) }

      def part(role, note, *given, **more)
        Object.new.tap do |made|
          mock(role).new('/h', '/f', *given, **more) { made }
          mock(made).run { [note] }.ordered
        end
      end

      before do
        mock(Uninstall::SettingsCleanup)
          .new('/h/settings.json', '/h/dude/settings.json', '/f') { cleanup }
        mock(cleanup).run { ['settings'] }.ordered
        mock(Uninstall::Eviction).at('/h', '/f', '/d', live) { dudes }.ordered
        mock(dudes).run { ['ann'] }.ordered
        part(Uninstall::Steps::Parked, 'parked', ['ann'])
        part(Uninstall::Steps::Bars, 'bars')
        mock(cleanup).record_left? { record }.ordered
      end

      context 'when each part is good' do
        let(:keep) { [] }

        before do
          part(Uninstall::StateFiles, 'state', keep: keep)
          mock(Uninstall::Steps::Rest).new('/h') { rest }
          mock(rest).tidy.ordered
          mock(rest).run(so_far) { ['rest'] }.ordered
        end

        it 'runs each part and keeps the notes in order' do
          expect { run }.to change { notes.dup }.to([*so_far, 'rest'])
        end

        context 'when a line of the record is still in the settings' do
          let(:record) { true }
          let(:keep) { ['dude/settings.json'] }

          it('keeps dude/settings.json') { expect(run).to include('state') }
        end
      end

      context 'when the state part fails' do
        before do
          mock(Uninstall::StateFiles).new('/h', '/f', keep: []) { raise 'boom' }
          dont_allow(Uninstall::Mover).move
        end

        it('takes no file out') { expect { run }.to raise_error('boom') }
      end
    end
  end
end
