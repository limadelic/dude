require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/sentence_command'
require_relative 'usage_examples'

describe Dude::Helpers::SentenceCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos] }
  let(:registry) { Object.new }
  let(:actions) { Dude::Helpers::SentenceCommand::ACTIONS }

  describe 'doms' do
    let(:words) { %w[doms] }
    let(:doms) { Object.new }

    before { stub(Dude::Helpers::DomsCommand).new(words, registry) { doms } }

    it 'calls the doms command' do
      mock(doms).call
      sut.call
    end

    context 'when the doms command exits 1' do
      before { stub(doms).call { exit 1 } }

      it 'exits 1' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end
  end

  describe '#call' do
    [
      [%w[silos], 'list'],
      [%w[dom fig on], 'on'],
      [%w[silos off], 'off'],
      [%w[silo otter rm], 'rm'],
      [%w[silo otter -rm], '-rm'],
      [%w[silo otter eli], 'eli'],
      [%w[dom zoo sort], 'sort'],
      [%w[silo wren mv plum], 'mv'],
      [%w[silos color green], 'color'],
      [%w[new solo robin dom fig], 'new'],
      [%w[nags on it], 'message']
    ].each do |sentence, word|
      context "when the sentence is #{sentence.join(' ')}" do
        let(:words) { sentence }
        let(:command) { Object.new }

        before do
          stub(actions[word]).new(words, registry) { command }
        end

        it 'calls the command of the word' do
          mock(command).call
          sut.call
        end
      end
    end

    context 'when the sort of a dom is unknown' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }

      before do
        stub(actions['sort']).new(words, registry) { sort }
        stub(sort).call do
          raise Dude::Dom::Unknown, 'dom error: no label for zoo'
        end
      end

      it 'aborts with the message' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end

    [
      %w[silos color gren],
      %w[silo otter color gren]
    ].each do |sentence|
      context "when the sentence is #{sentence.join(' ')}" do
        let(:words) { sentence }

        it_behaves_like 'the usage'
      end
    end
  end
end
