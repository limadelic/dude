require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/lists/twins'

module Dude
  module Dudes
    module Lists
      describe Twins do
        let(:registry) { Object.new }
        let(:sut) { described_class.new(registry) }
        let(:rows) { [] }
        let(:failed) do
          'claude is not on PATH, install it from https://code.claude.com ' \
            'and open a new terminal'
        end
        let(:label) { '/fig' }

        before do
          stub(Files).realpath { |path| path }
          stub(registry).doms { { 'fig' => { 'label' => label } } }
          mock(Claude::Agents).new.mock!.rows('--all') { rows }
          stub(Claude::Job::Reader).new.stub!.call { [] }
        end

        def row(id, name = 'finch', cwd = '/fig')
          {
            'name' => name, 'sessionId' => id, 'state' => 'idle',
            'status' => 'busy', 'cwd' => cwd, 'startedAt' => 'nine'
          }
        end

        def session(id)
          {
            'name' => 'finch', 'sessionId' => id, 'state' => 'idle',
            'status' => 'busy', 'cwd' => '/fig', 'startedAt' => 'nine',
            'color' => nil
          }
        end

        def stray(id, cwd)
          {
            'name' => 'finch', 'sessionId' => id, 'state' => 'idle',
            'cwd' => cwd
          }
        end

        def twin = { name: 'finch', sessions: [session('one'), session('two')] }

        def json(twins, strays) = JSON.pretty_generate(twins:, strays:)

        def status
          sut.run
        rescue SystemExit
          nil
        end

        context 'with no sessions' do
          before { mock(Terminal).puts(json([], [])) }

          it('prints no twins and no strays with no sessions') { sut.run }
        end

        context 'with two sessions of one name' do
          let(:rows) { [row('one'), row('two')] }

          before { mock(Terminal).puts(json([twin], [])) }

          it('prints the twin with both sessions') { sut.run }
        end

        context 'with one session in two rows' do
          let(:rows) { [row('one'), row('one')] }

          before { mock(Terminal).puts(json([], [])) }

          it('is empty') { sut.run }
        end

        context 'with a session out of each dom' do
          let(:rows) { [row('one', 'finch', '/away')] }

          before { mock(Terminal).puts(json([], [stray('one', '/away')])) }

          it('prints the stray as JSON') { sut.run }
        end

        context 'with a dom labelled under the home' do
          let(:label) { '~/dom/fig' }
          let(:rows) { [row('one', 'finch', "#{Spec::Home.dir}/dom/fig")] }

          before { mock(Terminal).puts(json([], [])) }

          it('has no stray for a session in that dom') { sut.run }
        end

        context 'with a dom whose label is a link' do
          let(:label) { '/link' }
          let(:rows) { [row('one', 'finch', '/real')] }

          before do
            stub(Files).realpath('/link') { '/real' }
            stub(Files).realpath('/real') { '/real' }
            mock(Terminal).puts(json([], []))
          end

          it('has no stray for a session in the real folder') { sut.run }
        end

        context 'with a dom whose folder is gone' do
          let(:label) { '/gone' }
          let(:rows) { [row('one', 'finch', '/gone')] }

          before do
            stub(Files).realpath('/gone') { raise Files::Gone }
            mock(Terminal).puts(json([], []))
          end

          it('still has no stray for a session in that dom') { sut.run }
        end

        context 'without claude' do
          let(:rows) { raise Claude::Failure::Missing }

          before { mock(Terminal).abort(failed) { raise SystemExit } }

          it('says on stderr when claude is missing') { status }
        end
      end
    end
  end
end
