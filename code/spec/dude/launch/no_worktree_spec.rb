require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/no_worktree'

module Dude
  module Launch
    describe NoWorktree do
      let(:sut) { described_class.new }
      let(:reason) do
        'Worktrees are not allowed. Run the agent without isolation, ' \
      'in the dom folder on its branch.'
      end

      context 'when the agent asks for a worktree' do
        before do
          mock($stdin).read { '{"tool_input":{"isolation":"worktree"}}' }
          mock(terminal).warn(reason)
          mock(terminal).exit(2) { raise SystemExit.new(2) }
        end

        it('warns the reason and exits') do
          expect { sut.run }.to raise_error(SystemExit)
        end

        it('exits with status 2') do
          expect { sut.run }.to raise_error(having_attributes(status: 2))
        end
      end

      context 'when the agent asks for no worktree' do
        {
          'a remote isolation' => '{"tool_input":{"isolation":"remote"}}',
          'no isolation' => '{"tool_input":{}}',
          'no tool input' => '{}',
          'only a tool name' => '{"tool_name":"Agent"}',
          'a string tool input' => '{"tool_input":"worktree"}',
          'an empty array' => '[]',
          'null' => 'null',
          'broken JSON' => 'not json',
          'empty input' => ''
        }.each do |kase, text|
          context "with #{kase}" do
            before do
              mock($stdin).read { text }
              dont_allow(terminal).warn
              dont_allow(terminal).exit
            end

            it("lets the agent go on with #{kase}") { sut.run }
          end
        end
      end
    end
  end
end
