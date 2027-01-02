require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/key/key_line'

module Dude
  module Local
    module Key
      describe KeyLine do
        let(:sut) { described_class.new(text, 'role', 'nest') }

        context 'when the key is in a section' do
          let(:text) { "# silo\n- role: old\n## Todo\n- dew: d\n" }
          let(:result) { "# silo\n- role: nest\n## Todo\n- dew: d\n" }

          it('replaces that line where it stands') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when the key is not at the start of a line' do
          let(:text) { "- gig: role: old\n## Todo\n" }
          let(:result) { "- gig: role: old\n## Todo\n- role: nest\n" }

          it('adds the key to the end of Todo') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when Todo has lines' do
          let(:text) { "## Todo\n- dew: d\n\n## Next\n" }
          let(:result) { "## Todo\n- dew: d\n- role: nest\n\n## Next\n" }

          it('adds the key after the Todo lines') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when the last line of Todo has no newline' do
          let(:text) { "## Todo\n- dew: d" }
          let(:result) { "## Todo\n- dew: d\n- role: nest\n" }

          it('starts the key on a new line') { expect(sut.call).to eq(result) }
        end

        context 'when Todo is empty' do
          let(:text) { "## Todo\n\n## Next\n" }
          let(:result) { "## Todo\n- role: nest\n\n## Next\n" }

          it('adds the key under the Todo heading') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when there is no Todo' do
          let(:text) { "# silo\n- dew: d\n" }
          let(:result) { "# silo\n- dew: d\n\n## Todo\n- role: nest\n" }

          it('adds a Todo section at the end') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when the key is cut' do
          let(:sut) { described_class.new(text, 'role', nil) }
          let(:text) { "# silo\n- role: old\n## Todo\n- dew: d\n" }
          let(:result) { "# silo\n## Todo\n- dew: d\n" }

          it('removes the line of the key') { expect(sut.call).to eq(result) }
        end

        context 'when the key is riley and the Riley section has lines' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "## Riley\n- keep\n\n## Todo\n" }
          let(:result) { "## Riley\n- keep\n- riley: nest\n\n## Todo\n" }

          it('adds the riley to the Riley section') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when the key is riley and there is no heading' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "# silo\n- dew: d\n" }
          let(:result) { "# silo\n- dew: d\n\n## Riley\n- riley: nest\n" }

          it('adds a Riley section at the end') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when the key is riley and Todo is the first section' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "## Todo\n- dew: d\n" }
          let(:result) { "## Riley\n- riley: nest\n\n## Todo\n- dew: d\n" }

          it('adds a Riley section before Todo') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when the key is riley and Locals is the first section' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "## Locals\n- dew: d\n\n## Todo\n" }
          let(:result) do
            "## Locals\n- dew: d\n\n## Riley\n- riley: nest\n\n## Todo\n"
          end

          it('adds a Riley section after Locals') do
            expect(sut.call).to eq(result)
          end
        end

        context 'when riley is in an empty Riley and in Todo' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "## Riley\n\n## Todo\n- riley: old\n" }
          let(:result) { "## Riley\n- riley: nest\n\n## Todo\n- riley: old\n" }

          it('keeps Todo') { expect(sut.call).to eq(result) }
        end

        context 'when riley is in Todo and there is no Riley section' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "## Todo\n- riley: old\n" }
          let(:result) { "## Riley\n- riley: nest\n\n## Todo\n- riley: old\n" }

          it('keeps Todo') { expect(sut.call).to eq(result) }
        end

        context 'when the key is in Rules and in Todo' do
          let(:text) { "## Rules\n- role: old\n## Todo\n- role: old\n" }
          let(:result) { "## Rules\n- role: old\n## Todo\n- role: nest\n" }

          it('replaces only the Todo line') { expect(sut.call).to eq(result) }
        end

        context 'when riley is in Riley and in Todo' do
          let(:sut) { described_class.new(text, 'riley', 'nest') }
          let(:text) { "## Riley\n- riley: old\n\n## Todo\n- riley: old\n" }
          let(:result) { "## Riley\n- riley: nest\n\n## Todo\n- riley: old\n" }

          it('replaces the Riley line') { expect(sut.call).to eq(result) }
        end

        context 'when the key is only in Rules and there is no Todo' do
          let(:text) { "## Rules\n- role: old\n" }
          let(:result) { "## Rules\n- role: nest\n" }

          it('replaces the line in Rules') { expect(sut.call).to eq(result) }
        end

        context 'when the key to cut is in Rules and in Todo' do
          let(:sut) { described_class.new(text, 'role', nil) }
          let(:text) { "## Rules\n- role: old\n## Todo\n- role: old\n" }
          let(:result) { "## Rules\n- role: old\n## Todo\n" }

          it('cuts only the line in Todo') { expect(sut.call).to eq(result) }
        end

        context 'when the key to cut is not there' do
          let(:sut) { described_class.new(text, 'role', nil) }
          let(:text) { "## Todo\n- dew: d\n" }
          let(:miss) { 'No line for role to cut' }

          it('refuses') { expect { sut.call }.to raise_error(Refusal, miss) }
        end

        context 'when the row is asked for a line in Todo' do
          let(:text) { "## Todo\n- dew: d\n- role: old\n" }

          it('gives the numbered row') { expect(sut.row).to eq('2  role: old') }
        end

        context 'when the row is asked for a line in Rules after two items' do
          let(:text) { "## Rules\n- dew: d\n- gig: e\n- role: old\n## Todo\n" }

          it('counts Rules items') { expect(sut.row).to eq('3  role: old') }
        end

        context 'when the row is asked for a line above any heading' do
          let(:text) { "- role: old\n## Todo\n- dew: d\n" }

          it('gives the top row') { expect(sut.row).to eq('1  role: old') }
        end
      end
    end
  end
end
