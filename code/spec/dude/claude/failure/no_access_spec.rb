require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/claude/failure/no_access'

module Dude
  module Claude
    module Failure
      describe NoAccess do
        let(:home) { '/home/walter' }
        let(:claude) { '/home/walter/.claude' }
        let(:sentence) { "no access to ~/.claude, type: chmod u+rwX #{claude}" }

        before do
          stub(Env).home { home }
          stub(Files).exist?(home) { true }
          stub(Files).exist?(claude) { true }
          stub(Files).readable?(claude) { false }
          stub(Files).writable?(claude) { false }
        end

        def says(error) = NoAccess.new(error).message

        def open_place(path)
          stub(Files).exist?(path) { true }
          stub(Files).readable?(path) { true }
          stub(Files).writable?(path) { true }
          stub(Files).directory?(path) { true }
          stub(Files).executable?(path) { true }
        end

        it('names a closed place') do
          expect(says(Files::Refused.new(claude))).to eq(sentence)
        end

        context 'when the error names a missing file in a closed folder' do
          let(:tmp) { "#{claude}/.settings123.tmp" }

          before { stub(Files).exist?(tmp) { false } }

          it('names the closed folder') do
            expect(says(Files::Refused.new(tmp))).to eq(sentence)
          end
        end

        context 'when a missing path sits under a closed folder' do
          let(:missing) { "#{home}/notes" }
          let(:error) { Files::Refused.new(missing) }

          before do
            open_place(home)
            stub(Files).exist?(missing) { false }
            stub(Files).exist?('/home') { true }
            stub(Files).readable?('/home') { false }
          end

          it('keeps the message') { expect(says(error)).to eq(error.message) }
        end

        context 'when the error names an open file' do
          let(:file) { "#{claude}/settings.json" }

          before do
            stub(Files).exist?(file) { true }
            stub(Files).readable?(file) { true }
            stub(Files).writable?(file) { true }
            stub(Files).directory?(file) { false }
          end

          it('names the folder of the file') do
            expect(says(Files::Refused.new(file))).to eq(sentence)
          end
        end

        context 'when a rename names two paths and the second is closed' do
          let(:from) { "#{home}/notes" }
          let(:pair) { Files::Refused.new("(#{from}, #{claude})") }

          before do
            open_place(from)
            open_place(home)
          end

          it('names the closed path') do
            expect(says(pair)).to eq(sentence)
          end
        end

        context 'when a folder has no execute bit' do
          let(:folder) { "#{claude}/cache" }
          let(:cache) do
            "no access to ~/.claude/cache, type: chmod u+rwX #{folder}"
          end

          before do
            stub(Files).exist?(folder) { true }
            stub(Files).readable?(folder) { true }
            stub(Files).writable?(folder) { true }
            stub(Files).directory?(folder) { true }
            stub(Files).executable?(folder) { false }
          end

          it('names the folder itself') do
            expect(says(Files::Refused.new(folder))).to eq(cache)
          end
        end

        context 'when nothing is closed' do
          let(:file) { "#{home}/notes" }
          let(:error) { Files::Refused.new(file) }

          before do
            open_place(file)
            open_place(home)
          end

          it('keeps the message of the error') do
            expect(says(error)).to eq(error.message)
          end
        end

        context 'when the home has a space' do
          let(:claude) { '/home/walter/my home/.claude' }
          let(:spaced) do
            'no access to ~/my home/.claude, ' \
              'type: chmod u+rwX /home/walter/my\ home/.claude'
          end

          before { stub(Files).exist?('/home/walter/my home') { true } }

          it('escapes the chmod path') do
            expect(says(Files::Refused.new(claude))).to eq(spaced)
          end
        end

        describe '.denied?' do
          def denied?(number)
            NoAccess.denied?(SystemCallError.new(nil, number))
          end

          { 'EPERM' => 1, 'EACCES' => 13, 'EROFS' => 30 }.each do |name, number|
            it("is true for #{name}") { expect(denied?(number)).to be(true) }
          end

          it('is false for ENOENT') do
            expect(NoAccess.denied?(Files::Gone.new)).to be(false)
          end
        end
      end
    end
  end
end
