require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/owned'

module Dude
  module Dom
    module Jobs
      describe Owned do
        let(:sut) { described_class.new('plum', parentage) }
        let(:parentage) { Object.new }
        let(:reader) { Object.new }
        let(:jobs) do
          [
            { name: 'oak ⑂ fig', sessionId: 's1' },
            { name: 'oak ⑂ fig', sessionId: 's2' },
            { name: 'ash', sessionId: 's3' },
            { name: 'oak ⑂ fig', sessionId: 's4' }
          ]
        end
        let(:ids) { sut.call.map { |job| job[:sessionId] } }

        def file(exists)
          Object.new.tap { |double| stub(double).exist? { exists } }
        end

        before do
          mock(Claude::Job::Reader).new { reader }
          stub(reader).call { jobs }
          stub(parentage).dom('oak ⑂ fig') { 'plum' }
          stub(parentage).dom('ash') { 'elm' }
          stub(Dudes::Birth::TranscriptFile).new('s1') { file(true) }
          stub(Dudes::Birth::TranscriptFile).new('s2') { file(false) }
          stub(Dudes::Birth::TranscriptFile).new('s3') { file(true) }
          stub(Dudes::Birth::TranscriptFile).new('s4') { file(true) }
        end

        it('moves a fork by its parent dom') { expect(ids).to eq(%w[s1 s4]) }
      end
    end
  end
end
