require_relative '../../spec_helper'
require 'dude/uninstall/state_files'

module Dude
  class Uninstall
    class StateFiles
      describe StateFiles do
        let(:args) { { keep: keep, git: git, mover: mover } }
        let(:sut) { described_class.new('/h', '/f', **args) }
        let(:keep) { [] }
        let(:git) { Object.new }
        let(:mover) { Object.new }
        let(:there) { [] }
        let(:texts) { {} }
        let(:tracked) { [] }
        let(:result) { sut.run }
        let(:reason) { 'git tracks it or cannot check it' }
        let(:note) { 'status.json (not written by dude)' }
        let(:status_json) { '{"base":{"s1":"x"},"days_left":3}' }
        let(:cache) do
          '{"updated_at":"2026-01-01T00:00:00Z","spend":1.5,"limit":10}'
        end

        before do
          PATHS.each do |path|
            stub(files).file?("/h/#{path}") { there.include?("/h/#{path}") }
            stub(git).tracked?("/h/#{path}") { tracked.include?("/h/#{path}") }
          end
          texts.each { |path, text| stub(files).read(path) { text } }
        end

        context 'with the state files dude wrote' do
          let(:dude_files) do
            %w[
              dude/bar.json dude/settings.json dude/usage_cache.json
              dude/usage_cache.json.lock .spend-cache.json status.json
            ]
          end
          let(:there) { dude_files.map { "/h/#{_1}" } }
          let(:texts) do
            { '/h/status.json' => status_json, '/h/.spend-cache.json' => cache }
          end

          before do
            dude_files.each do |path|
              mock(mover).move("/h/#{path}", "/f/#{path}") { true }
            end
          end

          it('moves each state file into the folder') do
            expect(result).to eq []
          end
        end

        context 'with a status file that has all five keys' do
          let(:there) { ['/h/status.json'] }
          let(:texts) { { '/h/status.json' => all_keys } }
          let(:keys) { %w[base spent date month_spend_at_day_start days_left] }
          let(:all_keys) { JSON.generate(keys.to_h { [_1, 1] }) }

          before do
            mock(mover).move('/h/status.json', '/f/status.json') { true }
          end

          it('moves it into the folder') { expect(result).to eq [] }
        end

        context 'with a kept file' do
          let(:keep) { ['dude/settings.json'] }
          let(:there) { ['/h/dude/settings.json'] }

          before { dont_allow(mover).move }

          it('keeps a file of the keep list') { expect(result).to eq [] }
        end

        context 'with a file that git tracks' do
          let(:there) { ['/h/status.json'] }
          let(:tracked) { ['/h/status.json'] }
          let(:note) { "status.json (#{reason})" }

          before { dont_allow(mover).move }

          it('keeps it and names why') { expect(result).to eq [note] }
        end

        context 'with a status file that cannot be read' do
          let(:there) { ['/h/status.json'] }

          before do
            stub(files).read('/h/status.json') { raise files.refused }
            dont_allow(mover).move
          end

          it('names it as not written by dude') { expect(result).to eq [note] }
        end

        not_dude = [
          '[1]', '{}', '{"mine":1}', '{"base":{},"mine":1}', 'not json'
        ]
        not_dude.each do |text|
          context "with a status file of #{text}" do
            let(:there) { ['/h/status.json'] }
            let(:texts) { { '/h/status.json' => text } }

            before { dont_allow(mover).move }

            it('keeps it and names it') { expect(result).to eq [note] }
          end
        end

        context 'with two state files dude did not write' do
          let(:there) { ['/h/status.json', '/h/.spend-cache.json'] }
          let(:texts) do
            %w[/h/status.json /h/.spend-cache.json].to_h { [_1, '[1]'] }
          end
          let(:why) { 'not written by dude' }
          let(:both) { [".spend-cache.json (#{why})", "status.json (#{why})"] }

          before { dont_allow(mover).move }

          it('names them in the order of PATHS') { expect(result).to eq both }
        end

        context 'with a cache file that has a key dude does not write' do
          let(:there) { ['/h/.spend-cache.json'] }
          let(:texts) do
            { '/h/.spend-cache.json' => '{"updated_at":"x","mine":1}' }
          end
          let(:note) { '.spend-cache.json (not written by dude)' }

          before { dont_allow(mover).move }

          it('keeps it and names it') { expect(result).to eq [note] }
        end

        context 'with an empty cache file' do
          let(:there) { ['/h/.spend-cache.json'] }
          let(:texts) { { '/h/.spend-cache.json' => '{}' } }
          let(:note) { '.spend-cache.json (not written by dude)' }

          before { dont_allow(mover).move }

          it('keeps it and names it') { expect(result).to eq [note] }
        end

        context 'with files of the user beside the state' do
          let(:there) do
            %w[
              /h/skills/mine/SKILL.md /h/agents/mine.md /h/hooks/mine.rb
              /h/shell.zshrc /h/dude/bar.json /h/status.json
            ]
          end
          let(:texts) { { '/h/status.json' => status_json } }

          before do
            mock(mover).move('/h/dude/bar.json', '/f/dude/bar.json') { true }
            mock(mover).move('/h/status.json', '/f/status.json') { true }
          end

          it('moves only the state files') { expect(result).to eq [] }
        end

        context 'with the default Files, GitCheck and Mover' do
          context 'with a status file' do
            let(:sut) { described_class.new('/h', '/f') }
            let(:git_check) { Object.new }

            before do
              PATHS.each do |path|
                stub(Files).file?("/h/#{path}") { path == 'status.json' }
              end
              stub(Files).read('/h/status.json') { status_json }
              mock(GitCheck).new { git_check }
              stub(git_check).tracked?('/h/status.json') { false }
              mock(Mover)
                .move('/h/status.json', '/f/status.json') { true }
            end

            it('moves it through the defaults') { expect(result).to eq [] }
          end

          context 'with a GitCheck that says the file is tracked' do
            let(:sut) { described_class.new('/h', '/f', mover: mover) }
            let(:there) { ['/h/status.json'] }
            let(:tracked) { ['/h/status.json'] }
            let(:note) { "status.json (#{reason})" }

            before { mock(GitCheck).new { git } }

            it('keeps it and names why') { expect(result).to eq [note] }
          end

          context 'with a file that cannot move' do
            let(:sut) { described_class.new('/h', '/f', git: git) }
            let(:there) { ['/h/status.json'] }
            let(:texts) { { '/h/status.json' => status_json } }

            before do
              mock(Mover)
                .move('/h/status.json', '/f/status.json') { false }
            end

            it('names it') do
              expect(result).to eq ['status.json (cannot move)']
            end
          end
        end
      end
    end
  end
end
