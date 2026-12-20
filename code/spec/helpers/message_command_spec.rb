require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/message_command'

describe Dude::Helpers::MessageCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom elm please push your work] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:agents) { Object.new }
  let(:live) { [{ 'name' => 'elm.fern' }, { 'name' => 'elm.reed' }] }
  let(:silos) do
    [
      Dude::Helpers::MoveTarget.new('elm.fern', 'f1', 'elm'),
      Dude::Helpers::MoveTarget.new('elm.reed', 'r1', 'elm')
    ]
  end
  let(:failed) { {} }
  let(:sent) { [] }

  before do
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { silos }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows.with_no_args { live }
    stub(Dude::Silo::Message).new do |name, text|
      sent << [name, text]
      sender(name)
    end
  end

  def sender(name)
    reason = failed[name]
    Object.new.tap do |object|
      stub(object).call { raise Dude::Silo::Claude::Failed, reason if reason }
    end
  end

  describe '#call' do
    it 'prints the set and the message, then sends it to each silo' do
      expect { sut.call }.to output(<<~OUT).to_stdout
        dom elm: please push your work
        sent to elm.fern
        sent to elm.reed
      OUT
      expect(sent).to eq(
        [
          ['elm.fern', 'please push your work'],
          ['elm.reed', 'please push your work']
        ]
      )
    end

    context 'when a silo is not live' do
      let(:live) { [{ 'name' => 'elm.reed' }] }

      it 'says it is off and sends it nothing' do
        expect { sut.call }.to output(<<~OUT).to_stdout
          dom elm: please push your work
          elm.fern is off
          sent to elm.reed
        OUT
        expect(sent).to eq([['elm.reed', 'please push your work']])
      end
    end

    context 'when a silo does not get the message' do
      let(:failed) { { 'elm.fern' => 'no answer from elm.fern' } }

      it 'prints the failure, sends to the others and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(<<~OUT).to_stdout
          dom elm: please push your work
          failed: elm.fern: no answer from elm.fern
          sent to elm.reed
        OUT
        expect(sent.size).to eq(2)
      end
    end

    context 'when the filter is a silos word with a minus color' do
      let(:words) { %w[silos -color hi] }
      let(:silos) { [] }

      it 'is a message to the set' do
        expect { sut.call }.to output("silos -color: hi\n").to_stdout
      end
    end

    context 'when a silos word is taken out of the set' do
      let(:words) { %w[silos -silos hi] }
      let(:silos) { [] }

      it 'is a message to the empty set, not too wide' do
        expect { sut.call }.to output("silos -silos: hi\n").to_stdout
      end
    end

    context 'when the silo is unknown' do
      let(:words) { %w[silo gecko hi] }

      before do
        stub(targets).call { Dude::Silo::Exact.abort_missing('silo', 'gecko') }
      end

      it 'prints no set line and sends nothing' do
        expect do
          expect { sut.call }.to raise_error(SystemExit)
        end.to output('').to_stdout
        expect(sent).to eq([])
      end

      it 'names the unknown silo on stderr and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("no silo named gecko\n").to_stderr
      end
    end

    context 'when every filter is silos' do
      let(:words) { %w[silos silos hi there] }

      it 'fails as too wide and sends nothing' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: set too wide\n").to_stdout
        expect(sent).to eq([])
      end
    end

    context 'when there is no filter' do
      let(:words) { %w[hi there] }

      it 'fails as too wide and sends nothing' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: set too wide\n").to_stdout
        expect(sent).to eq([])
      end
    end
  end
end
