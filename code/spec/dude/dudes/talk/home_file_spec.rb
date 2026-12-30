require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/home_file'

module Dude
  module Dudes
    module Talk
      describe HomeFile do
        let(:home) { '/h/fig' }
        let(:path) { "#{home}/CLAUDE.md" }
        let(:registry) { '/h/roster.json' }
        let(:rows) do
          { 'ann' => { 'home' => '/h/ann' }, 'fig' => { 'home' => home } }
        end
        let(:roster) { JSON.generate('silos' => rows) }
        let(:text) { "You are fig.\n" }
        let(:exists) { true }
        let(:label) { "Your CLAUDE.md: #{path}" }
        let(:lines) { [label, text] }
        let(:pointer) do
          "Read #{path} now, all of it, before you do anything else."
        end
        let(:stranger) do
          "not a dude of this machine: #{home}; " \
      'open claude there and answer the trust prompt'
        end
        let(:sut) { described_class.new(path, registry, nil) }

        before do
          stub(Files).exist?(path) { exists }
          stub(Files).size(path) { text.bytesize }
          stub(Files).read(path) { text }
          stub(Files).found(registry, encoding: 'UTF-8') { roster }
          lines.each { mock(Terminal).puts(_1) }
        end

        context 'when the folder is the home of a roster row' do
          it('prints the path line, then the file') { sut.call }

          context 'when the home of the row ends in a slash' do
            let(:rows) { { 'fig' => { 'home' => "#{home}/" } } }

            it('prints the path line, then the file') { sut.call }
          end

          context 'when the path has a dot folder' do
            let(:sut) do
              described_class.new("#{home}/./CLAUDE.md", registry, nil)
            end

            it('prints the path line, then the file') { sut.call }
          end

          context 'when the file is over 10000 bytes' do
            let(:text) { 'x' * 10_001 }
            let(:lines) { [label, pointer] }

            it('prints the path line, then a pointer') { sut.call }
          end

          context 'when the file is exactly 10000 bytes' do
            let(:text) { 'x' * 10_000 }

            it('prints the path line, then the whole file') { sut.call }
          end

          context 'when the file is the local of the dude' do
            let(:path) { "#{home}/CLAUDE.local.md" }
            let(:text) { "# fig\n" }
            let(:label) do
              "Your local: #{path}. Your riley, todos and rules go in it, " \
          'and in no other CLAUDE.local.md.'
            end

            it('prints the local line with its rule, then the file') do
              sut.call
            end
          end

          context 'with the default registry' do
            let(:reader) { described_class::Reader.path }
            let(:sut) { described_class.new(path, reader, nil) }

            before do
              mock(Roster::Reader).path { registry }
            end

            it('reads the roster of the registry') { sut.call }
          end
        end

        context 'when a fork row has no home and comes first' do
          let(:fork) { { 'fork' => 'w' } }
          let(:rows) { { 'fig ⑂ w' => fork, 'fig' => { 'home' => home } } }

          it('prints the path line, then the file') { sut.call }
        end

        context 'when the session has a fork folder with the file' do
          let(:sut) { described_class.new(path, registry, 'f1') }
          let(:copy) { '/forks/f1/CLAUDE.md' }
          let(:lines) { ['old rules'] }

          before do
            stub(Env).forks { '/forks' }
            stub(Files).directory?('/forks/f1') { true }
            stub(Files).exist?(copy) { true }
            stub(Files).read(copy) { 'old rules' }
            stub(Files).size(copy) { 9 }
          end

          it('prints the file of the fork folder') { sut.call }

          context 'when the copy is over 10000 bytes' do
            let(:lines) do
              ["Read #{copy} now, all of it, before you do anything else."]
            end

            before { stub(Files).size(copy) { 10_001 } }

            it('prints a pointer to the copy') { sut.call }
          end
        end

        context 'when the session has no fork folder yet' do
          let(:sut) { described_class.new(path, registry, 'f1') }
          let(:seat) { Object.new }

          before do
            stub(Env).forks { '/forks' }
            stub(Env).claude { '/fig' }
            stub(Files).directory?('/forks') { true }
            stub(Files).directory?('/forks/f1') { false }
            mock(described_class::Seat).new('f1', claude: '/fig') { seat }
            mock(seat).call
          end

          it('seats the session, then prints the file') { sut.call }
        end

        context 'when the forks folder is not there' do
          let(:sut) { described_class.new(path, registry, 'f1') }

          before do
            stub(Env).forks { '/forks' }
            stub(Files).directory?('/forks/f1') { false }
            stub(Files).directory?('/forks') { false }
            dont_allow(described_class::Seat).new
          end

          it('seats nothing') { sut.call }
        end

        context 'when the fork folder has no file of that name' do
          let(:path) { "#{home}/CLAUDE.local.md" }
          let(:sut) { described_class.new(path, registry, 'f1') }
          let(:lines) { [] }

          before do
            stub(Env).forks { '/forks' }
            stub(Files).directory?('/forks/f1') { true }
            stub(Files).exist?('/forks/f1/CLAUDE.local.md') { false }
            dont_allow(Terminal).puts
          end

          it('prints nothing') { sut.call }
        end

        context 'when the folder is not the home of any row' do
          let(:rows) do
            {
              'ann' => { 'home' => '/h/ann' },
              'fig' => { 'home' => '/h/other' }
            }
          end
          let(:lines) { [stranger] }

          it('prints the stranger line, not the file') { sut.call }
        end

        context 'when the roster has the dudes key' do
          let(:roster) { JSON.generate('dudes' => rows) }

          it('prints the path line, then the file') { sut.call }
        end

        context 'when the roster has no dudes' do
          let(:roster) { '{}' }
          let(:lines) { [stranger] }

          it('prints the stranger line') { sut.call }
        end

        context 'when the roster is missing' do
          let(:roster) { nil }
          let(:lines) { [stranger] }

          it('prints the stranger line') { sut.call }
        end

        context 'when the file is missing' do
          let(:exists) { false }
          let(:lines) { [] }

          before { dont_allow(Terminal).puts }

          it('prints nothing') { sut.call }
        end

        context 'with the default files' do
          let(:sut) { described_class.new(path, registry, nil) }
          let(:lines) { [] }

          before do
            mock(Files).exist?(path) { false }
            dont_allow(Terminal).puts
          end

          it('prints nothing') { sut.call }
        end
      end
    end
  end
end
