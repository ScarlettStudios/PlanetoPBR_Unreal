$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "PlaneToPBRVariants.ps1")

$repoRoot = Split-Path -Parent $PSScriptRoot
$variantsRoot = Join-Path $repoRoot "Artifacts/Variants"
$testRoot = Join-Path $variantsRoot "EngineGuardTests-$([Guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path (Join-Path $testRoot "Build") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $testRoot "Plugins") -Force | Out-Null

function Set-TestEngineVersion {
	param([version]$Version)
	@{ MajorVersion = $Version.Major; MinorVersion = $Version.Minor; PatchVersion = $Version.Build } |
		ConvertTo-Json | Set-Content -LiteralPath (Join-Path $testRoot "Build/Build.version") -Encoding UTF8
}

function Assert-TestEngineRejected {
	param([string]$Variant, [string]$ExpectedError)
	try {
		Assert-PlaneToPBREngine -EngineDir $testRoot -Variant $Variant
	} catch {
		if ($_.Exception.Message -ne $ExpectedError) { throw }
		return
	}
	throw "$Variant accepted an engine that should fail with '$ExpectedError'."
}

try {
	foreach ($variant in @("Standard", "MCP")) {
		Assert-TestEngineRejected -Variant $variant -ExpectedError "An installed Unreal Engine with Build.version is required."
	}
	Set-TestEngineVersion "5.7.4"
	Assert-TestEngineRejected -Variant Standard -ExpectedError "Standard requires UE 5.8.0 or later; this installation is 5.7.4."
	Set-TestEngineVersion "5.8.0"
	Assert-PlaneToPBREngine -EngineDir $testRoot -Variant Standard
	Set-TestEngineVersion "5.8.2"
	Assert-TestEngineRejected -Variant MCP -ExpectedError "MCP requires UE 5.8.3 or later; this installation is 5.8.2."
	Set-TestEngineVersion "5.8.3"
	Assert-TestEngineRejected -Variant MCP -ExpectedError "MCP engine integration unavailable: expected one ModelContextProtocol.uplugin."

	$pluginModules = @{
		ModelContextProtocol = @("ModelContextProtocol", "ModelContextProtocolEngine", "ModelContextProtocolEditor")
		ToolsetRegistry = @("ToolsetRegistry")
	}
	foreach ($name in $pluginModules.Keys) {
		$pluginRoot = Join-Path $testRoot "Plugins/$name"
		foreach ($module in $pluginModules[$name]) {
			$moduleRoot = Join-Path $pluginRoot "Source/$module"
			New-Item -ItemType Directory -Path $moduleRoot -Force | Out-Null
			New-Item -ItemType File -Path (Join-Path $moduleRoot "$module.Build.cs") | Out-Null
		}
		@{ Modules = @($pluginModules[$name] | ForEach-Object { @{ Name = $_ } }) } |
			ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $pluginRoot "$name.uplugin") -Encoding UTF8
	}
	foreach ($version in @("5.8.3", "5.9.0", "5.10.0", "6.0.0")) {
		Set-TestEngineVersion $version
		Assert-PlaneToPBREngine -EngineDir $testRoot -Variant Standard
		Assert-PlaneToPBREngine -EngineDir $testRoot -Variant MCP
	}
	Remove-Item -LiteralPath (Join-Path $testRoot "Plugins/ToolsetRegistry/Source/ToolsetRegistry/ToolsetRegistry.Build.cs")
	Assert-TestEngineRejected -Variant MCP -ExpectedError "MCP engine integration is missing supported module: ToolsetRegistry"
	Write-Host "PlaneToPBR minimum engine version and MCP dependency checks passed."
} finally {
	$resolvedTestRoot = (Resolve-Path -LiteralPath $testRoot).Path
	$resolvedVariantsRoot = (Resolve-Path -LiteralPath $variantsRoot).Path + [IO.Path]::DirectorySeparatorChar
	if ($resolvedTestRoot.StartsWith($resolvedVariantsRoot, [StringComparison]::OrdinalIgnoreCase)) {
		Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
	}
}
