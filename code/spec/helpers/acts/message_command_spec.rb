require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/acts/message_command'

describe Dude::Helpers::Acts::MessageCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom elm please push your work] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:agents) { Object.new }
  let(:live) { [{ 'name' => 'elm.fern' }, { 'name' => 'elm.reed' }] }
  let(:dudes) do
    [
      Dude::Helpers::MoveTarget.new('elm.fern', 'f1', 'elm'),
      Dude::Helpers::MoveTarget.new('elm.reed', 'r1', 'elm')
    ]
  end
  let(:failed) { {} }
  let(:kinds) { {} }
  let(:sent) { [] }

  before do
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows.with_no_args { live }
    stub(Dude::Dudes::Talk::Message).new do |name, text|
      sent << [name, text]
      sender(name)
    end
  end

  def sender(name)
    reason = failed[name]
    Object.new.tap do |object|
      stub(object).call { outcome(name, reason) }
    end
  end

  def outcome(name, reason)
    raise Dude::Dudes::Claude::Failed, reason if reason

    kinds.fetch(name, :sent)
  end

  describe '#call' do
    it 'prints the message and the dude for each one that got it' do
      expect { sut.call }.to output(<<~OUT).to_stdout
        “please push your work” → sent to elm.fern
        “please push your work” → sent to elm.reed
      OUT
      expect(sent).to eq(
        [
          ['elm.fern', 'please push your work'],
          ['elm.reed', 'please push your work']
        ]
      )
    end

    context 'when a dude is not live' do
      let(:live) { [{ 'name' => 'elm.reed' }] }

      it 'says it is off and sends it nothing' do
        expect { sut.call }.to output(<<~OUT).to_stdout
          elm.fern is off
          “please push your work” → sent to elm.reed
        OUT
        expect(sent).to eq([['elm.reed', 'please push your work']])
      end
    end

    context 'when a dude is held' do
      let(:kinds) { { 'elm.fern' => :held } }

      it 'says held by and exits 0' do
        expect do
          expect { sut.call }.not_to raise_error
        end.to output(<<~OUT).to_stdout
          “please push your work” → held by elm.fern
          “please push your work” → sent to elm.reed
        OUT
      end
    end

    context 'when no dude is live' do
      let(:live) { [] }

      it 'says each is off and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(<<~OUT).to_stdout
          elm.fern is off
          elm.reed is off
        OUT
      end
    end

    context 'when the set is empty' do
      let(:words) { %w[dom elm hi] }
      let(:dudes) { [] }

      it 'prints 0 dudes and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("0 dudes\n").to_stdout
      end
    end

    context 'when the words are a loops filter and nobody is found' do
      let(:words) { %w[loops how are you] }
      let(:dudes) { [] }

      it 'prints 0 dudes and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("0 dudes\n").to_stdout
      end
    end

    context 'when the words are a nags filter and nobody is found' do
      let(:words) { %w[nags how are you] }
      let(:dudes) { [] }

      it 'prints 0 dudes and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a dude does not get the message' do
      let(:failed) { { 'elm.fern' => 'no answer from elm.fern' } }

      it 'prints the failure, sends to the others and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(<<~OUT).to_stdout
          failed: elm.fern: no answer from elm.fern
          “please push your work” → sent to elm.reed
        OUT
        expect(sent.size).to eq(2)
      end
    end

    context 'when the filter is a ls word with a minus color' do
      let(:words) { %w[ls -color hi] }
      let(:dudes) { [] }

      it 'is a message to the set' do
        expect do
          expect { sut.call }.to raise_error(SystemExit)
        end.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a ls word is taken out of the set' do
      let(:words) { %w[ls -ls hi] }
      let(:dudes) { [] }

      it 'is a message to the empty set, not too wide' do
        expect do
          expect { sut.call }.to raise_error(SystemExit)
        end.to output("0 dudes\n").to_stdout
      end
    end

    context 'when the dude is unknown' do
      let(:words) { %w[@ gecko hi] }

      before do
        stub(targets).call { Dude::Dudes::Lists::Exact.abort_missing('@', 'gecko') }
      end

      it 'prints nothing and sends nothing' do
        expect do
          expect { sut.call }.to raise_error(SystemExit)
        end.to output('').to_stdout
        expect(sent).to eq([])
      end

      it 'names the unknown dude on stderr and exits 1' do
        expect_refusal("failed: no dude named gecko\n") { sut.call }
      end
    end

    context 'when every filter is ls' do
      let(:words) { %w[ls ls hi there] }

      it 'fails as too wide and sends nothing' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end
          .to output("failed: that means more than one dude: name one\n")
          .to_stdout
        expect(sent).to eq([])
      end
    end

    context 'when there is no filter' do
      let(:words) { %w[hi there] }

      it 'prints the usage and sends nothing' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("Usage: dude FILTERS [COMMAND]\n").to_stderr
        expect(sent).to eq([])
      end
    end
  end
end
