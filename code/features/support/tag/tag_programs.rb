require_relative '../du_stub'
require_relative '../tcr_stub'
require_relative '../rug_stub'

module TagPrograms
  include DuStub, TcrStub, RugStub

  def tag_programs(scenario)
    names = scenario.tags.map(&:name)
    green = names.include?('@tcr:green')
    tag_du if names.include?('@du')
    tag_rug(names) if names.include?('@rug')
    tag_tcr(green) if names.intersect?(%w[@tcr @tcr:green])
  end
end
