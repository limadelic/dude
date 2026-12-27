require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/plan_file'

describe Dude::Helpers::Notes::PlanFile do
  include RR::DSL

  let(:sut) { described_class.new('lana', 'matrix') }
  let(:plans) { ["- matrix: /data/plans/matrix.md\n"] }
  let(:body) { Object.new }
  let(:want) { '/data/plans/matrix.md' }

  before do
    stub(Dude::Local::Resolver).path_of('lana') { '/data/lana/lana.md' }
    stub(Dude::Local::Body).new('/data/lana/lana.md', 'plans') { body }
    stub(body).lines { plans }
  end

  describe '#path' do
    it('takes the whole rest as the path') { expect(sut.path).to eq(want) }

    context 'with commas before the path' do
      let(:plans) { ["- matrix: how, it works, /data/plans/matrix.md\n"] }

      it('takes the rest after the last comma') { expect(sut.path).to eq(want) }
    end

    context 'with a relative path' do
      let(:plans) { ["- matrix: plans/mars/matrix.md\n"] }
      let(:want) { '/data/lana/plans/mars/matrix.md' }

      it('starts at the folder of the local') { expect(sut.path).to eq(want) }
    end

    context 'with another line that names the id' do
      let(:plans) do
        [
          "- note: see - matrix: here, plans/no.md\n",
          "- matrix: /data/plans/matrix.md\n"
        ]
      end

      it('takes the line starting with the id') { expect(sut.path).to eq(want) }
    end

    context 'with no line for the id' do
      let(:plans) { ["- moon: /data/plans/moon.md\n"] }

      it('gives nil') { expect(sut.path).to be_nil }
    end
  end
end
