require "rspec/core/rake_task"

desc "Roda os testes unitarios"
RSpec::Core::RakeTask.new(:spec) do |task|
  task.pattern = "spec/**/*_spec.rb"
end

task default: :spec
