require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/claude/job/state_file'

module Dude
  module Claude
    module Job
      describe StateFile do
        let(:sut) { described_class.new(path, lock: lock) }
        let(:lock) { Object.new }
        let(:held) { Object.new }
        let(:path) { '/fixture/jobs/fan/state.json' }
        let(:state) do
          { 'name' => 'fan', 'state' => 'working', 'cwd' => '/old' }
        end
        let(:changes) { { 'cwd' => '/new' } }
        let(:merged) { state.merge(changes) }
        let(:pretty) { JSON.pretty_generate(state) }
        let(:files) { { path => pretty } }
        let(:saved) { files[path] }
        let(:bak) { files["#{path}.bak"] }
        let(:parsed) { JSON.parse(saved) }

        before do
          stub(lock).key(path) { 'key' }
          stub(lock).new('key') { held }
          stub(held).call { |&block| block.call }
          stub(Files).read(path) { files[path] }
          stub(Files).write(anything, anything) { |f, t| files[f] = t }
        end

        describe 'a pretty file' do
          let(:want) { JSON.pretty_generate(merged) }

          before { sut.merge(changes) }

          it 'writes the merged fields, pretty' do
            expect(saved).to eq(want)
          end

          it 'keeps the field order' do
            expect(parsed.keys).to eq(state.keys)
          end

          it 'keeps the old text in a .bak' do
            expect(bak).to eq(pretty)
          end
        end

        describe 'a one-line file' do
          let(:want) { JSON.generate(merged) }

          before do
            files[path] = JSON.generate(state)
            sut.merge(changes)
          end

          it 'writes the merged fields, one line' do
            expect(saved).to eq(want)
          end
        end

        describe 'a file with a newline at the end' do
          let(:want) { "#{JSON.pretty_generate(merged)}\n" }

          before do
            files[path] = "#{pretty}\n"
            sut.merge(changes)
          end

          it 'keeps the newline at the end' do
            expect(saved).to eq(want)
          end
        end

        describe 'a one-line file with a newline at the end' do
          let(:want) { "#{JSON.generate(merged)}\n" }

          before do
            files[path] = "#{JSON.generate(state)}\n"
            sut.merge(changes)
          end

          it 'writes one line with the newline' do
            expect(saved).to eq(want)
          end
        end

        describe 'nothing changes' do
          let(:changes) { { 'cwd' => '/old' } }

          before { dont_allow(Files).write }

          it 'writes no file when nothing changes' do
            sut.merge(changes)
          end
        end

        describe 'remove' do
          let(:state) do
            { 'name' => 'fan', 'color' => 'red', 'resumeSessionId' => nil }
          end
          let(:want) do
            JSON.pretty_generate({ 'name' => 'fan', 'resumeSessionId' => nil })
          end

          before { sut.remove('color') }

          it 'takes the key out, keeps the rest' do
            expect(saved).to eq(want)
          end

          it 'keeps a null field' do
            expect(parsed.fetch('resumeSessionId')).to be_nil
          end
        end

        describe 'remove of a key leaves a longer key with its name' do
          let(:state) do
            { 'name' => 'fan', 'color' => 'red', 'colors' => 'blue' }
          end

          before { sut.remove('color') }

          it('keeps the longer key') { expect(parsed['colors']).to eq('blue') }
        end

        describe 'remove of a key that is not in the file' do
          let(:state) { { 'name' => 'fan', 'resumeSessionId' => nil } }

          before { dont_allow(Files).write }

          it 'writes no file when the key is missing' do
            sut.remove('color')
          end
        end

        describe '.path' do
          let(:found) { described_class.path('fan', '/fixture') }

          it('joins the job id') { expect(found).to eq(path) }
        end

        describe '.paths' do
          let(:found) { described_class.paths('/fixture') }

          before { stub(Files).glob('/fixture/jobs/*/state.json') { [path] } }

          it('lists each job') { expect(found).to eq([path]) }
        end

        describe 'a move of a job with a color' do
          let(:state) do
            { 'name' => 'otter', 'color' => 'orange', 'cwd' => '/old' }
          end

          before { sut.merge(changes) }

          it 'keeps the color' do
            expect(parsed['color']).to eq('orange')
          end
        end

        describe 'the lock' do
          before { mock(held).call { |&block| block.call } }

          it('holds the lock for the write') { sut.merge(changes) }
        end

        describe 'when the lock does not yield' do
          before do
            stub(held).call
            dont_allow(Files).read(path)
            dont_allow(Files).write
          end

          it('reads and writes only in the lock') { sut.merge(changes) }
        end
      end
    end
  end
end
