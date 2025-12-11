# frozen_string_literal: true

Given('a repository with meta-manager initialized') do
  MetaManager::Config.initialize_config(
    sc_uri: 'https://github.com/user/repo.git',
    tool_prefix: 'style',
    tool_uri: 'https://github.com/user/tool.git'
  )
end

Given('the repository is in EXPANDED state') do
  config = MetaManager::Config.load
  config.update_state('EXPANDED') unless config.state == 'EXPANDED'
end

Given('the repository is in CONTRACTED state') do
  config = MetaManager::Config.load
  config.update_state('CONTRACTED') unless config.state == 'CONTRACTED'
end

Given('metadata exists for {string} in the mirror') do |filename|
  FileUtils.mkdir_p('.meta-manager/mirror')
  metadata_dir = ".meta-manager/mirror/.file__#{filename}"
  FileUtils.mkdir_p(metadata_dir)
  File.write("#{metadata_dir}/styler.json.ld", '{"color": "red", "@context": "style:default", "@id": "sc:' + filename + '"}')
end

Given('metadata exists for {string} at {string}') do |filename, path|
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, '{"color": "blue", "@context": "style:default", "@id": "sc:' + filename + '"}')
end

When('I run {string}') do |command|
  @command_output = nil
  @command_error = nil
  @command_exit_code = 0

  begin
    case command
    when 'meta-manager expand'
      MetaManager::Expander.new.execute
      @command_output = "Repository expanded successfully"
    when 'meta-manager contract'
      MetaManager::Contractor.new.execute
      @command_output = "Repository contracted successfully"
    when 'meta-manager status'
      config = MetaManager::Config.load
      @command_output = "Current state: #{config.state}\nSource URI: #{config.sc_uri}\nTool prefixes: #{config.tool_prefixes.join(', ')}"
    else
      raise "Unknown command: #{command}"
    end
  rescue => e
    @command_error = e.message
    @command_exit_code = 1
  end
end

Then('the command should succeed') do
  expect(@command_exit_code).to eq(0)
  expect(@command_error).to be_nil
end

Then('the command should fail') do
  expect(@command_exit_code).to eq(1)
  expect(@command_error).not_to be_nil
end

Then('the error message should contain {string}') do |text|
  expect(@command_error).to include(text)
end

Then('the repository state should be {string}') do |state|
  config = MetaManager::Config.load
  expect(config.state).to eq(state)
end

Then('metadata for {string} should exist at {string}') do |filename, path|
  expect(File.exist?(path)).to be true
end

Then('the mirror directory should be empty') do
  if Dir.exist?('.meta-manager/mirror')
    entries = Dir.entries('.meta-manager/mirror') - ['.', '..']
    expect(entries).to be_empty
  end
end

Then('the directory {string} should not exist') do |path|
  expect(Dir.exist?(path)).to be false
end

Then('the output should contain {string}') do |text|
  expect(@command_output).to include(text)
end
