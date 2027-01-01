require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/move'

module Dude
  module Dudes
    module Dom
      module Jobs
        describe Move do
          let(:sut) { described_class.new(dom, name) }
          let(:dom) { 'rec' }
          let(:name) { 'rec ⑂ fandango' }
          let(:home) { '/fixture/home' }
          let(:claude) { "#{home}/.claude" }
          let(:label) { "#{home}/dom/rec🦁" }
          let(:id) { 'a1b2' }
          let(:source) { "#{claude}/projects/-old/#{id}.jsonl" }
          let(:source_dir) { "#{claude}/projects/-old/#{id}" }
          let(:target) { "#{claude}/projects/-fixture-home-dom-rec🦁" }
          let(:linked) { "#{target}/#{id}.jsonl" }
          let(:state_path) { "#{claude}/jobs/fan/state.json" }
          let(:session_path) { "#{claude}/sessions/17.json" }
          let(:other_path) { "#{claude}/sessions/18.json" }
          let(:files) { {} }
          let(:dirs) { [] }
          let(:links) { [] }
          let(:transcripts) { [source] }
          let(:sessions) { [session_path, other_path] }
          let(:roster) { {} }
          let(:loads) { 1 }
          let(:job_file) { Object.new }
          let(:live_file) { Object.new }
          let(:registry) do
            Object.new.tap do |r|
              stub(r).roster { roster }
              stub(r).doms { { dom => { 'label' => label } } }
              stub(r).removed_rows { {} }
            end
          end
          let(:moved_state) {
            { 'cwd' => label, 'originCwd' => label, 'linkScanPath' => linked }
          }
          let(:live_session) { { 'cwd' => label, 'nameSource' => 'user' } }
          let(:state) do
            {
              'name' => name, 'sessionId' => id, 'state' => 'working',
              'cwd' => home, 'originCwd' => home, 'linkScanPath' => source
            }
          end
          let(:session) do
            { 'sessionId' => id, 'cwd' => home, 'nameSource' => 'peer' }
          end
          let(:other) { { 'sessionId' => 'zz99', 'cwd' => home } }
          let(:unknown) { raise_error(Unknown, text) }

          before do
            stub(Env).home { home }
            stub(Files).glob { |pattern| glob(pattern) }
            stub(Files).exist? { |path| files.key?(path) }
            stub(Files).directory? { |path| dirs.include?(path) }
            stub(Files).symlink? { |path| links.include?(path) }
          end

          before do
            stub(Files).read { |path| files.fetch(path) }
            stub(Roster::Reader).new { registry }
            mock(registry).load.times(loads)
          end

          before do
            files[source] = ''
            files[state_path] = JSON.pretty_generate(state)
            files[session_path] = JSON.generate(session)
            files[other_path] = JSON.generate(other)
          end

          def glob(pattern)
            found = {
              "#{claude}/jobs/*/state.json" => [state_path],
              "#{claude}/projects/*/#{id}.jsonl" => transcripts,
              "#{claude}/sessions/*.json" => sessions
            }
            found.fetch(pattern, [])
          end

          def stub_files
            stub(Claude::Job::StateFile).new(state_path) { job_file }
            stub(Claude::Job::StateFile).new(session_path) { live_file }
          end

          describe 'a fork not yet moved' do
            before { stub_files }

            describe 'in order' do
              let(:dirs) { [source_dir] }

              before do
                stub(live_file).merge
                mock(Files).mkdir_p(target).ordered
                mock(Files).mv(source, linked).ordered
                mock(Files).symlink(linked, source).ordered
              end

              before do
                mock(Files).mv(source_dir, "#{target}/#{id}").ordered
                mock(Files).symlink("#{target}/#{id}", source_dir).ordered
                mock(job_file).merge(moved_state).ordered
              end

              it('makes the folder, moves, links back, then writes state') do
                sut.call
              end
            end

            describe 'saved' do
              let(:dirs) { [source_dir] }

              before do
                stub(Files).mkdir_p
                stub(Files).mv
                stub(Files).symlink
              end

              describe 'the job state' do
                before do
                  stub(live_file).merge
                  mock(job_file).merge(moved_state)
                end

                it('sends the transcript link and label to the job state') do
                  sut.call
                end
              end

              describe 'the live session' do
                before do
                  stub(job_file).merge
                  mock(live_file).merge(live_session)
                end

                it('sends the label and name source to the live session') do
                  sut.call
                end
              end

              describe 'another session' do
                before do
                  stub(job_file).merge
                  stub(live_file).merge
                  dont_allow(Claude::Job::StateFile).new(other_path)
                end

                it('sends nothing to a session of another id') { sut.call }
              end
            end

            describe 'moves the transcript' do
              before do
                stub(Files).mkdir_p
                stub(Files).symlink
                stub(job_file).merge
                stub(live_file).merge
              end

              context 'when the label has a space' do
                let(:label) { "#{home}/dom/rec  🦁" }
                let(:target) { "#{claude}/projects/-fixture-home-dom-rec  🦁" }

                before { mock(Files).mv(source, linked) }

                it('moves the transcript to the project dir of the label') do
                  sut.call
                end
              end

              context 'when the label has a dot' do
                let(:label) { "#{home}/dom/rec.one" }
                let(:target) { "#{claude}/projects/-fixture-home-dom-rec-one" }

                before { mock(Files).mv(source, linked) }

                it('moves the transcript to the project dir with no dot') do
                  sut.call
                end
              end

              context 'when the dom is a fork' do
                let(:dom) { 'fig ⑂ feat' }
                let(:label) { "#{home}/dom/fig ⑂ feat" }
                let(:target) do
                  "#{claude}/projects/-fixture-home-dom-fig ⑂ feat"
                end

                before { mock(Files).mv(source, linked) }

                it('moves the transcript to the project dir of the label') do
                  sut.call
                end
              end

              context 'when the dom is a fork and there is no dir' do
                let(:dom) { 'fig ⑂ feat' }
                let(:label) { "#{home}/dom/fig ⑂ feat" }
                let(:target) do
                  "#{claude}/projects/-fixture-home-dom-fig ⑂ feat"
                end

                before do
                  mock(Files).mv(source, linked)
                  dont_allow(Files).mv(source_dir, "#{target}/#{id}")
                end

                it('moves no dir') { sut.call }
              end
            end
          end

          describe 'with a job id' do
            let(:sut) { described_class.new(dom, name, job: 'pine') }
            let(:pine) { "#{claude}/jobs/pine/state.json" }

            before do
              stub_files
              files[pine] = JSON.generate(state)
              stub(Files).mkdir_p
              stub(Files).mv
              stub(Files).symlink
              stub(job_file).merge
              stub(live_file).merge
              mock(Claude::Job::StateFile).new(pine) { job_file }
            end

            it('reads the state of that job id') { sut.call }
          end

          describe 'a fork already moved' do
            before do
              stub_files
              files[linked] = ''
              files[state_path] = JSON.pretty_generate(state.merge(moved_state))
              files[session_path] = JSON.generate(session.merge(live_session))
              stub(job_file).merge
              stub(live_file).merge
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
              dont_allow(Files).symlink
            end

            it('moves nothing') { sut.call }
          end

          describe 'a cleared job' do
            before do
              stub_files
              files[state_path] = JSON.pretty_generate(
                state.merge('sessionId' => 'old9', 'resumeSessionId' => id)
              )
              stub(Files).mkdir_p
              stub(Files).symlink
              stub(live_file).merge
              mock(Files).mv(source, linked)
              mock(job_file).merge(moved_state)
            end

            it('moves the log of the session of now, not the first one') do
              sut.call
            end
          end

          describe 'with a place' do
            let(:place) { "#{label}/den" }
            let(:placed_state) do
              { 'cwd' => place, 'originCwd' => place, 'linkScanPath' => linked }
            end
            let(:placed_live) { { 'cwd' => place, 'nameSource' => 'user' } }
            let(:sut) { described_class.new(dom, name, place:) }
            let(:target) { "#{claude}/projects/-fixture-home-dom-rec🦁-den" }
            let(:loads) { 0 }

            before do
              stub_files
              stub(Files).mkdir_p(target)
              stub(Files).symlink(linked, source)
              stub(job_file).merge(placed_state)
              stub(live_file).merge(placed_live)
              mock(Files).mv(source, linked)
            end

            it('moves the transcript to the place, not the dom label') do
              sut.call
            end
          end

          describe 'two sessions of the id' do
            let(:more_path) { "#{claude}/sessions/19.json" }
            let(:more_file) { Object.new }
            let(:sessions) { [session_path, more_path, other_path] }

            before do
              files[more_path] = JSON.generate(session)
              stub(Claude::Job::StateFile).new(state_path) { job_file }
              mock(Claude::Job::StateFile).new(session_path) { live_file }
              mock(Claude::Job::StateFile).new(more_path) { more_file }
              dont_allow(Claude::Job::StateFile).new(other_path)
              stub(Files).mkdir_p(target)
              stub(Files).mv(source, linked)
              stub(Files).symlink(linked, source)
              stub(job_file).merge(moved_state)
              mock(live_file).merge(live_session)
              mock(more_file).merge(live_session)
            end

            it('updates every session of the id') { sut.call }
          end

          describe 'check' do
            before do
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
              dont_allow(Files).symlink
              dont_allow(Claude::Job::StateFile).new
            end

            context 'with the transcript in the target' do
              before { files[linked] = '' }

              it('passes') { expect { sut.check }.not_to raise_error }
            end

            context 'with the transcript in another folder' do
              it('passes and moves nothing') do
                expect { sut.check }.not_to raise_error
              end
            end

            context 'with a link to the transcript first' do
              let(:transcripts) do
                ["#{claude}/projects/-link/#{id}.jsonl", source]
              end

              before { links << transcripts.first }

              it('checks the file, not the link') do
                expect(sut.check).to eq(source)
              end
            end

            context 'with no transcript' do
              let(:transcripts) { [] }
              let(:text) { 'no transcript for a1b2' }

              it('raises unknown, writes nothing') do
                expect { sut.check }.to unknown
              end

              context 'when it is the fork d1' do
                let(:name) { 'rec ⑂ dew' }
                let(:id) { 'd1' }
                let(:text) { 'no transcript for d1' }

                it('names the fork, writes nothing') do
                  expect { sut.check }.to unknown
                end
              end
            end
          end

          describe 'unknown job name' do
            let(:name) { 'nobody' }
            let(:text) { 'no dude named nobody' }
            let(:unknown) { raise_error(StandardError, text) }

            before do
              stub(NoDude).named(name, registry) do
                StandardError.new(text)
              end
              files[state_path] = JSON.generate(state.merge('name' => 'other'))
              dont_allow(Claude::Job::StateFile).new
            end

            describe 'call' do
              let(:loads) { 2 }

              it('raises unknown and writes nothing') do
                expect { sut.call }.to unknown
              end
            end

            describe 'check' do
              it('raises unknown, writes nothing') do
                expect { sut.check }.to unknown
              end
            end
          end

          describe 'a job that is off' do
            let(:roster) { { name => {} } }
            let(:text) { 'rec ⑂ fandango is off' }

            before do
              files[state_path] = JSON.generate(state.merge('name' => 'other'))
              dont_allow(Claude::Job::StateFile).new
            end

            describe 'call' do
              let(:loads) { 2 }

              it('raises it is off') { expect { sut.call }.to unknown }
            end

            describe 'check' do
              it('raises it is off') { expect { sut.check }.to unknown }
            end

            describe 'live?' do
              let(:loads) { 0 }

              it('is false') { expect(sut.live?).to be_falsy }
            end
          end

          describe 'a job found by its session id' do
            let(:sut) { described_class.new(dom, name, id:) }

            before do
              files[state_path] = JSON.generate(state.merge('name' => 'fog'))
            end

            describe 'check' do
              it('checks its transcript') { expect(sut.check).to eq(source) }
            end

            describe 'live?' do
              let(:loads) { 0 }

              it('is live') { expect(sut.live?).to be_truthy }
            end
          end
        end
      end
    end
  end
end
