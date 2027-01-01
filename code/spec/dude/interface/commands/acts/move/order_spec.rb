require_relative '../../../../../spec_helper'
require 'dude/interface/commands/acts/move_command'

module Dude
  module Interface
    module Commands
      module Acts
        describe MoveCommand do
          let(:sut) { described_class.new(words, nil, crew) }
          let(:crew) { Object.new }
          let(:reed) { Dudes::Moves::MoveTarget.new('reed', 'id-reed', 'fig') }
          let(:oak) { Dudes::Moves::MoveTarget.new('oak', 'id-oak', 'fig') }
          let(:renamed) do
            Dudes::Moves::MoveTarget.new('pine', 'id-reed', 'fig')
          end
          let(:dudes) { [reed] }
          let(:fork_off) { [Dudes::Dom::Unknown, 'crow is off'] }
          let(:taken) { [Refusal, 'pine is there already'] }
          let(:stop) { raise_error(SystemExit) }

          before { stub(crew).dudes { dudes } }

          shared_examples 'a refusal' do |text|
            let(:error) { { class: Refusal, message: text, status: 1 } }
            let(:refusal) { raise_error(an_object_having_attributes(error)) }

            before do
              dont_allow(Terminal).puts
              dont_allow(crew).takeover
              dont_allow(crew).rename
              dont_allow(crew).rehome
              dont_allow(crew).move
            end

            it('stops quietly') { expect { sut.call }.to refusal }
          end

          shared_examples 'a move to' do |dom|
            before do
              mock(crew).open!(dom)
              mock(crew).check(dudes, dom)
              stub(crew).label(dom)
              mock(crew).takeover.ordered
              mock(crew).move(dudes, dom).ordered
            end

            it('moves the dude') { sut.call }
          end

          shared_examples 'a move with a fork that is off' do |dom|
            before do
              mock(crew).open!(dom)
              stub(crew).label(dom)
              stub(crew).check(dudes, dom) { raise(*fork_off) }
              dont_allow(crew).takeover
              dont_allow(crew).move
            end

            it('stops at the fork') do
              expect { sut.call }.to raise_error(*fork_off)
            end
          end

          shared_examples 'an unknown dom' do |dom|
            before do
              mock(crew).open!(dom) { raise Refusal, "unknown dom: #{dom}" }
              dont_allow(crew).free!
              dont_allow(crew).check
            end

            it_behaves_like 'a refusal', "unknown dom: #{dom}"
          end

          shared_examples 'a rename to a taken name' do
            before do
              mock(crew).free!(dudes, 'pine') { raise(*taken) }
            end

            it_behaves_like 'a refusal', 'pine is there already'
          end

          describe 'mv X' do
            let(:words) { %w[@ reed mv plum] }

            before do
              stub(crew).known?('plum') { true }
              dont_allow(crew).free!
              dont_allow(crew).rename
              dont_allow(crew).rehome
            end

            it_behaves_like 'a move to', 'plum'
            it_behaves_like 'a move with a fork that is off', 'plum'
          end

          describe 'mv X with the fork of a dom' do
            let(:words) { %w[@ reed mv fig ⑂ feat] }

            before do
              stub(crew).known?('fig ⑂ feat') { true }
              dont_allow(crew).free!
              dont_allow(crew).rename
              dont_allow(crew).rehome
            end

            it_behaves_like 'a move to', 'fig ⑂ feat'
          end

          describe 'mv dom X' do
            let(:words) { %w[@ reed mv dom fig] }

            before do
              dont_allow(crew).known?
              dont_allow(crew).free!
              dont_allow(crew).rename
              dont_allow(crew).rehome
            end

            it_behaves_like 'a move to', 'fig'
          end

          describe 'mv dom X fork Y' do
            let(:words) { %w[@ reed mv dom fig fork feat] }

            before do
              dont_allow(crew).known?
              dont_allow(crew).free!
              dont_allow(crew).rename
              dont_allow(crew).rehome
            end

            it_behaves_like 'a move to', 'fig ⑂ feat'
          end

          describe 'mv dom X with an unknown dom' do
            let(:words) { %w[@ reed mv dom gecko] }

            before { dont_allow(crew).known? }

            it_behaves_like 'an unknown dom', 'gecko'
          end

          describe 'mv dom with no dom after it' do
            let(:words) { %w[@ reed mv dom] }

            before { dont_allow(crew).known? }

            it_behaves_like 'an unknown dom', ''
          end

          describe 'mv X without a filter' do
            let(:words) { %w[mv plum] }

            before do
              dont_allow(crew).known?
              dont_allow(crew).open!
              dont_allow(crew).free!
              dont_allow(crew).check
            end

            it_behaves_like 'a refusal', 'mv needs a name'
          end

          describe 'mv X for everybody' do
            let(:words) { %w[ls mv plum] }

            before do
              dont_allow(crew).known?
              dont_allow(crew).open!
              dont_allow(crew).free!
              dont_allow(crew).check
            end

            it_behaves_like(
              'a refusal', 'that means more than one dude: name one'
            )
          end

          describe 'mv NEW dom X' do
            let(:words) { %w[@ reed mv pine dom plum] }
            let(:dudes) { [reed, oak] }

            before { dont_allow(crew).known? }

            it_behaves_like 'an unknown dom', 'plum'

            context 'when the fork is off' do
              before do
                stub(crew).label('fig')
                mock(crew).free!(dudes, 'pine')
                dont_allow(crew).rename
                dont_allow(crew).rehome
              end

              it_behaves_like 'a move with a fork that is off', 'plum'
            end

            context 'when the name is taken' do
              before do
                mock(crew).open!('plum')
                dont_allow(crew).check
              end

              it_behaves_like 'a rename to a taken name'
            end

            context 'when the name is free' do
              before do
                stub(crew).label('fig')
                mock(crew).open!('plum').ordered
                mock(crew).free!(dudes, 'pine').ordered
                mock(crew).label('plum').ordered
                mock(crew).check(dudes, 'plum').ordered
                mock(crew).takeover.ordered
                stub(crew).fork?(reed) { false }
                mock(crew).rename([reed], 'pine', {}).ordered
                mock(crew).rehome(reed, 'pine', 'plum') { renamed }.ordered
                mock(crew).move([renamed], 'plum').ordered
              end

              it('moves the new name') { sut.call }
            end

            context 'when the old dom has no label' do
              before do
                mock(crew).open!('plum').ordered
                mock(crew).free!(dudes, 'pine').ordered
                mock(crew).label('fig') { raise Refusal, 'no label' }.ordered
                dont_allow(crew).takeover
                dont_allow(crew).rename
                dont_allow(crew).rehome
              end

              it('refuses') { expect { sut.call }.to raise_error(Refusal) }
            end
          end

          describe 'mv two words with no dom after them' do
            let(:words) { %w[@ reed pine dom] }

            before do
              stub(crew).known?('pine dom') { false }
              mock(Terminal).warn(Usage::TEXT)
              mock(Terminal).exit(1) { raise SystemExit }
              dont_allow(crew).open!
              dont_allow(crew).free!
              dont_allow(crew).check
              dont_allow(crew).takeover
              dont_allow(crew).rename
              dont_allow(crew).rehome
              dont_allow(crew).move
            end

            it('stops at usage') { expect { sut.call }.to stop }
          end

          describe 'mv four words with dom in the second place' do
            let(:words) { %w[@ reed pine dom plum extra] }

            before do
              stub(crew).known?('pine dom plum extra') { false }
              mock(Terminal).warn(Usage::TEXT)
              mock(Terminal).exit(1) { raise SystemExit }
              dont_allow(crew).open!
              dont_allow(crew).free!
              dont_allow(crew).check
              dont_allow(crew).takeover
              dont_allow(crew).rename
              dont_allow(crew).rehome
              dont_allow(crew).move
            end

            it('stops at usage') { expect { sut.call }.to stop }
          end

          describe 'a plain rename' do
            let(:words) { %w[@ reed mv pine] }

            before do
              stub(crew).known?('pine') { false }
              dont_allow(crew).open!
              dont_allow(crew).check
              dont_allow(crew).move
            end

            it_behaves_like 'a rename to a taken name'

            context 'when the name is free' do
              before do
                stub(crew).fork? { false }
                stub(crew).label('fig')
                dont_allow(crew).rehome
                mock(crew).free!(dudes, 'pine').ordered
                mock(crew).takeover.ordered
                mock(crew).rename(dudes, 'pine', {}).ordered
              end

              it('renames without a move') { sut.call }
            end

            context 'when the old dom has no label' do
              before do
                stub(crew).fork? { false }
                mock(crew).free!(dudes, 'pine').ordered
                mock(crew).label('fig') { raise Refusal, 'no label' }.ordered
                dont_allow(crew).takeover
                dont_allow(crew).rename
                dont_allow(crew).rehome
              end

              it('refuses') { expect { sut.call }.to raise_error(Refusal) }
            end
          end
        end
      end
    end
  end
end
