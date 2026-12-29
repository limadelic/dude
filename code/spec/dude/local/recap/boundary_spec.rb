require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/boundary'
require 'json'

module Dude
  module Local
    module Recap
      describe Boundary do
        let(:sut) { described_class.new(path) }
        let(:path) { '/zorb/session.jsonl' }
        let(:exists) { true }
        let(:old_time) { '2035-01-05T12:00:00.000Z' }
        let(:new_time) { '2035-01-07T12:00:00.000Z' }
        let(:older) { boundary(old_time) }
        let(:newer) { boundary(new_time) }
        let(:typed) { JSON.generate('type' => 'user', 'timestamp' => old_time) }
        let(:lines) { [older, typed, newer] }

        before do
          stub(Files).file?(path) { exists }
          stub(Files).foreach(path) { lines }
        end

        def boundary(time)
          JSON.generate(
            'type' => 'system', 'subtype' => 'compact_boundary',
            'timestamp' => time
          )
        end

        describe '#time' do
          it 'gives the time of the last compact boundary' do
            expect(sut.time).to eq(Time.parse(new_time))
          end

          context 'when there is no compact boundary' do
            let(:lines) { [typed] }

            it 'gives nil' do
              expect(sut.time).to be_nil
            end
          end

          context(
            'when a user record holds the boundary text in a tool result'
          ) do
            let(:result) do
              JSON.generate(
                'type' => 'user', 'timestamp' => new_time,
                'result' => { 'subtype' => 'compact_boundary' }
              )
            end
            let(:lines) { [older, result] }

            it 'skips it and gives the real boundary' do
              expect(sut.time).to eq(Time.parse(old_time))
            end
          end

          context 'when a user record has the boundary subtype' do
            let(:result) do
              JSON.generate(
                'type' => 'user', 'timestamp' => new_time,
                'subtype' => 'compact_boundary'
              )
            end
            let(:lines) { [older, result] }

            it 'skips it and gives the real boundary' do
              expect(sut.time).to eq(Time.parse(old_time))
            end
          end

          context 'when a system record holds the boundary text in a field' do
            let(:result) do
              JSON.generate(
                'type' => 'system', 'timestamp' => new_time,
                'data' => { 'subtype' => 'compact_boundary' }
              )
            end
            let(:lines) { [older, result] }

            it 'skips it and gives the real boundary' do
              expect(sut.time).to eq(Time.parse(old_time))
            end
          end

          context 'when a line with the boundary text is not JSON' do
            let(:lines) { [older, '"subtype":"compact_boundary" soon', newer] }

            it 'passes it over' do
              expect(sut.time).to eq(Time.parse(new_time))
            end
          end

          context 'when a boundary has a time that is not a time' do
            let(:bad) do
              JSON.generate(
                'type' => 'system', 'subtype' => 'compact_boundary',
                'timestamp' => 'soon'
              )
            end
            let(:lines) { [older, bad] }

            it 'passes it over' do
              expect(sut.time).to eq(Time.parse(old_time))
            end
          end

          context 'when a boundary has no time' do
            let(:bad) do
              JSON.generate('type' => 'system', 'subtype' => 'compact_boundary')
            end
            let(:lines) { [older, bad] }

            it 'passes it over' do
              expect(sut.time).to eq(Time.parse(old_time))
            end
          end

          context 'when the transcript is missing' do
            let(:exists) { false }

            it 'gives nil' do
              expect(sut.time).to be_nil
            end
          end
        end
      end
    end
  end
end
