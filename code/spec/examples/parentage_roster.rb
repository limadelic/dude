module Dude
  module Dudes
    shared_context 'with the roster of the dudes' do
      let(:roster) do
        {
          'oak' => { 'dom' => 'oak', 'type' => 'core' },
          'oak ⑂ sprout' => {
            'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
          },
          'oak ⑂ bud' => { 'dom' => 'oak', 'parent' => 'oak', 'fork' => 'fig' },
          'oak ⑂ mute' => { 'dom' => 'oak', 'parent' => 'oak' },
          'cedar' => { 'dom' => 'pine', 'type' => 'idol' },
          'cedar ⑂ kid' => {
            'dom' => 'pine', 'parent' => 'cedar', 'fork' => 'kid'
          },
          'pine ⑂ old' => { 'dom' => 'pine', 'type' => 'solo' },
          'cedar.kin' => {
            'dom' => 'pine', 'parent' => 'cedar', 'fork' => 'kin'
          },
          'otter ⑂ feat' => {
            'dom' => 'otter', 'parent' => 'otter', 'fork' => 'feat'
          }
        }
      end
    end
  end
end
