require_relative '../../../spec_helper'
require 'dude/start/uninstall/git_check'

module Dude
  module Start
    describe Uninstall::GitCheck do
      let(:sut) { described_class.new }
      let(:path) { '/h/w/a.json' }
      let(:tracked) { sut.tracked?(path) }
      let(:args) { ['git', '-C', '/h/w', 'ls-files', '--', 'a.json'] }
      let(:ok) { Object.new.tap { stub(_1).success?.with_no_args { true } } }
      let(:failed) do
        Object.new.tap { stub(_1).success?.with_no_args { false } }
      end

      def ascent(dir)
        dir == File.dirname(dir) ? [dir] : [dir, *ascent(File.dirname(dir))]
      end

      def stand_up(from, repo = nil)
        ascent(from).each do |dir|
          entry = File.join(dir, '.git')
          stub(Files).exist?(entry) { entry == repo }
        end
      end

      context 'with git that tracks the file' do
        before { mock(Shell).capture3(*args) { ["a.json\n", '', ok] } }

        it('says the file is tracked') { expect(tracked).to be true }
      end

      context 'with git that does not track the file in a repo' do
        before { mock(Shell).capture3(*args) { ['', '', ok] } }

        it('says the file is not tracked') { expect(tracked).to be false }
      end

      context 'with no git repo above the file' do
        before do
          stand_up('/h/w/a.json')
          mock(Shell).capture3(*args) { ['', 'fatal: not a repo', failed] }
        end

        it('says the file is not tracked') { expect(tracked).to be false }
      end

      context 'with a .git folder above the file' do
        before do
          stand_up('/h/w/a.json', '/h/w/.git')
          mock(Shell).capture3(*args) { ['', 'fatal', failed] }
        end

        it('says the file is tracked') { expect(tracked).to be true }
      end

      context 'with a .git file above the file, as a worktree has' do
        before do
          stand_up('/h/w/a.json', '/h/w/.git')
          mock(Shell).capture3(*args) { ['', 'fatal', failed] }
        end

        it('says the file is tracked') { expect(tracked).to be true }
      end

      context 'with a folder missing inside a repo' do
        let(:path) { '/h/w/gone/x.json' }
        let(:gone_args) do
          ['git', '-C', '/h/w/gone', 'ls-files', '--', 'x.json']
        end

        before do
          stand_up('/h/w/gone/x.json', '/h/w/.git')
          mock(Shell).capture3(*gone_args) { ['', 'cannot cd', failed] }
        end

        it('says the file is tracked') { expect(tracked).to be true }
      end

      context 'with a relative path' do
        let(:path) { 'a.json' }
        let(:args) { ['git', '-C', '.', 'ls-files', '--', 'a.json'] }
        let(:here) { File.expand_path('.') }

        before do
          stand_up(File.expand_path(path), "#{here}/.git")
          mock(Shell).capture3(*args) { ['', 'fatal', failed] }
        end

        it('checks from the folder it is in') { expect(tracked).to be true }
      end

      context 'with no git on the PATH' do
        before { stub(Shell).capture3(*args) { nil } }

        it('says the file is tracked') { expect(tracked).to be true }
      end

      context 'when git cannot be run for lack of permission' do
        before { stub(Shell).capture3(*args) { raise Files::Refused } }

        it('lets it through') do
          expect { tracked }.to raise_error(Files::Refused)
        end
      end

      context 'with the default Files' do
        before do
          mock(Files).exist?('/h/w/a.json/.git') { false }
          mock(Files).exist?('/h/w/.git') { true }
          mock(Shell).capture3(*args) { ['', 'fatal', failed] }
        end

        it('reads the repo from the disk') { expect(tracked).to be true }
      end
    end
  end
end
