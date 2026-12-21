require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/me_command'

describe Dude::Helpers::MeCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[me] }
  let(:registry) { Object.new }
  let(:session) { Object.new }
  let(:caller_name) { 'wren ⑂ sprig' }
  let(:roster) do
    {
      'wren' => { 'dom' => 'fig', 'type' => 'solo' },
      'wren ⑂ sprig' => {
        'dom' => 'fig', 'parent' => 'wren', 'fork' => 'sprig'
      }
    }
  end
  let(:local) { '/home/fig/.claude/silos/wren/CLAUDE.local.sprig.md' }
  let(:parentage) { Object.new }
  let(:parent) { 'wren' }

  before do
    stub(registry).roster { roster }
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
    stub(Dude::Local::Session).new { session }
    stub(session).name { caller_name }
    stub(Dude::Local::Resolver).new { Struct.new(:path).new(local) }
    stub(Dude::Silo::Parentage).new { parentage }
    stub(parentage).parent { parent }
  end

  describe '#call' do
    context 'when the caller is a fork' do
      it 'prints the name, dom, parent and local' do
        expect { sut.call }.to output(
          "wren ⑂ sprig\ndom: fig\nparent: wren\nlocal: #{local}\n"
        ).to_stdout
      end
    end

    context 'when the caller is a solo' do
      let(:caller_name) { 'wren' }
      let(:parent) { nil }

      it 'prints no parent line' do
        expect { sut.call }.to output(
          "wren\ndom: fig\nlocal: #{local}\n"
        ).to_stdout
      end
    end

    context 'when the verb is whoami' do
      let(:words) { %w[me whoami] }

      it 'prints the same identity as me' do
        expect { sut.call }.to output(
          "wren ⑂ sprig\ndom: fig\nparent: wren\nlocal: #{local}\n"
        ).to_stdout
      end
    end

    context 'when the verb is cat' do
      let(:words) { %w[me cat] }

      before { stub(File).exist?(local) { true } }

      it 'prints the whole local of the caller' do
        mock(Dude::Local::Text).read(local) { "# sprig\n\n## Todo\n" }
        expect { sut.call }.to output("# sprig\n\n## Todo\n").to_stdout
      end

      context 'when the local file is missing' do
        before { stub(File).exist?(local) { false } }

        it 'aborts with the ask for a row' do
          expect do
            expect { sut.call }.to raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          end.to output(
            "No local for wren ⑂ sprig: ask silo to add your row.\n"
          ).to_stderr
        end
      end
    end

    context 'when the verb is a section' do
      let(:words) { %w[me todo] }
      let(:section) { Object.new }

      before do
        stub(Dude::Helpers::SectionCommand).new(%w[silo wren ⑂ sprig todo], registry) { section }
      end

      it 'runs the section verb on the caller' do
        mock(section).call
        sut.call
      end
    end

    context 'when there is no session' do
      let(:caller_name) { nil }

      it 'aborts with failed no session' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no session\n").to_stderr
      end
    end

    context 'when the caller has no row' do
      let(:caller_name) { 'moth' }

      it 'aborts with the ask for a row' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(
          "No local for moth: ask silo to add your row.\n"
        ).to_stderr
      end
    end
  end
end
