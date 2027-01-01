require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/creation'

module Dude
  module Dudes
    module Dom
      describe Creation do
        let(:sut) { described_class.new(name, emoji, registry, folder, roster) }
        let(:name) { 'zulu' }
        let(:emoji) { '🦓' }
        let(:registry) { Object.new }
        let(:retired) { Object.new }
        let(:doms) { {} }
        let(:folder) { Object.new }
        let(:roster) { Object.new }

        before do
          stub(registry).retired { retired }
          stub(retired).doms { doms }
        end

        def status
          sut.call
        rescue SystemExit
          nil
        end

        shared_examples 'a made dom' do |bare, full|
          let(:links) { [['/fixture/here', bare], [bare, full]] }
          let(:row) do
            { 'label' => "~/dom/#{full}", 'path' => '/fixture/here' }
          end

          before do
            stub(folder).path { '/fixture/here' }
            stub(Terminal).puts
          end

          describe 'the links' do
            before do
              mock(folder).link(links)
              stub(roster).add('doms', bare, row)
            end

            it('are the name and the name with its emoji') { sut.call }
          end

          describe 'the row' do
            before do
              stub(folder).link(links)
              mock(roster).add('doms', bare, row)
            end

            it('has the label and the path') { sut.call }
          end
        end

        describe '#call' do
          it_behaves_like 'a made dom', 'zulu', 'zulu  🦓'

          context 'when the emoji has two code points' do
            let(:name) { 'wren' }
            let(:emoji) { "🏝\uFE0F" }

            it_behaves_like 'a made dom', 'wren', "wren  🏝\uFE0F"
          end

          context 'when the dom is made' do
            let(:links) { [['/fixture/here', 'zulu'], ['zulu', 'zulu  🦓']] }
            let(:row) do
              { 'label' => '~/dom/zulu  🦓', 'path' => '/fixture/here' }
            end

            before do
              stub(folder).path { '/fixture/here' }
              stub(folder).link(links)
              stub(roster).add('doms', 'zulu', row)
              mock(Terminal).puts('made: 🦓 zulu')
            end

            it('prints the made dom') { sut.call }
          end

          context 'when the roster is the default one' do
            let(:sut) { described_class.new(name, emoji, registry, folder) }
            let(:links) { [['/fixture/here', 'zulu'], ['zulu', 'zulu  🦓']] }
            let(:row) do
              { 'label' => '~/dom/zulu  🦓', 'path' => '/fixture/here' }
            end

            before do
              stub(Roster).new.with_no_args { roster }
              stub(folder).path { '/fixture/here' }
              stub(folder).link(links)
              stub(Terminal).puts
              mock(roster).add('doms', 'zulu', row)
            end

            it('adds the dom to the default roster') { sut.call }
          end

          context 'when the roster has the dom' do
            let(:doms) { { 'zulu' => { 'label' => '~/dom/zulu' } } }

            before do
              dont_allow(folder).link
              dont_allow(roster).add
              mock(Terminal).puts('zulu is there already')
              mock(Terminal).exit(1) { raise SystemExit }
            end

            it('says that it is there') { status }
          end
        end
      end
    end
  end
end
