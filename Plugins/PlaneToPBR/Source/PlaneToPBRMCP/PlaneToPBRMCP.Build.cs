using UnrealBuildTool;

public class PlaneToPBRMCP : ModuleRules
{
	public PlaneToPBRMCP(ReadOnlyTargetRules Target) : base(Target)
	{
		PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
		PublicDependencyModuleNames.AddRange(new string[]
		{
			"Core", "CoreUObject", "Engine", "ToolsetRegistry"
		});
		if (Target.Version.MajorVersion > 5 || (Target.Version.MajorVersion == 5 && Target.Version.MinorVersion >= 9))
		{
			PublicDependencyModuleNames.Add("AsyncFunctionResult");
		}
		PrivateDependencyModuleNames.AddRange(new string[]
		{
			"PlaneToPBR", "PlaneToPBREditor", "UnrealEd", "Json", "JsonUtilities",
			"ModelContextProtocol", "ModelContextProtocolEngine", "ModelContextProtocolEditor"
		});
	}
}
