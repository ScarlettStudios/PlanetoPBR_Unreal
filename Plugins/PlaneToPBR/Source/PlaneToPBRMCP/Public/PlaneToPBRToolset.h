#pragma once

#include "CoreMinimal.h"
#include "Misc/EngineVersionComparison.h"
#include "ToolsetRegistry/ToolsetDefinition.h"
#if UE_VERSION_OLDER_THAN(5, 9, 0)
#include "ToolsetRegistry/ToolCallAsyncResultString.h"
#else
#include "AsyncFunctionResult/AsyncFunctionResultString.h"
#endif
#include "PlaneToPBRToolset.generated.h"

/** Generate PBR textures, materials, and displaced planes in the active editor level. */
UCLASS()
class PLANETOPBRMCP_API UPlaneToPBRToolset : public UToolsetDefinition
{
	GENERATED_BODY()

public:
	/** Complete pending requests before editor shutdown. */
	static void CancelPendingOperations();
	/** Convert an image into imported textures, a material, and a displaced plane actor. Completes after generation finishes. */
	UFUNCTION(BlueprintCallable, meta = (AICallable), Category = "PlaneToPBR|MCP")
#if UE_VERSION_OLDER_THAN(5, 9, 0)
	static UToolCallAsyncResultString* GeneratePBRPlaneFromImage(
#else
	static UAsyncFunctionResultString* GeneratePBRPlaneFromImage(
#endif
		const FString& ImagePath, const FString& Prompt = TEXT(""),
		float PlaneWidthCm = 200.0f, int32 Subdivisions = 128, float DisplacementStrengthCm = 25.0f);

	/** Generate and download texture maps without importing assets. Returns texturePaths on completion. */
	UFUNCTION(BlueprintCallable, meta = (AICallable), Category = "PlaneToPBR|MCP")
#if UE_VERSION_OLDER_THAN(5, 9, 0)
	static UToolCallAsyncResultString* GeneratePBRTextures(
#else
	static UAsyncFunctionResultString* GeneratePBRTextures(
#endif
		const FString& ImagePath, const FString& Prompt = TEXT(""));

	/** Import depth, normal, roughness, mask, and the source color image. Returns contentPath and textureAssetPaths. */
	UFUNCTION(BlueprintCallable, meta = (AICallable), Category = "PlaneToPBR|MCP")
#if UE_VERSION_OLDER_THAN(5, 9, 0)
	static UToolCallAsyncResultString* ImportPBRTextures(
#else
	static UAsyncFunctionResultString* ImportPBRTextures(
#endif
		const FString& SourceImagePath, const TMap<FString, FString>& DownloadedTexturePaths);

	/** Build a material in a /Game content folder from basecolor, normal, roughness, and mask texture assets. */
	UFUNCTION(BlueprintCallable, meta = (AICallable), Category = "PlaneToPBR|MCP")
#if UE_VERSION_OLDER_THAN(5, 9, 0)
	static UToolCallAsyncResultString* CreatePBRMaterial(
#else
	static UAsyncFunctionResultString* CreatePBRMaterial(
#endif
		const FString& ContentPath, const TMap<FString, FString>& TextureAssetPaths);

	/** Build and spawn a displaced plane with the specified material and depth image. */
	UFUNCTION(BlueprintCallable, meta = (AICallable), Category = "PlaneToPBR|MCP")
#if UE_VERSION_OLDER_THAN(5, 9, 0)
	static UToolCallAsyncResultString* CreateDisplacedMesh(
#else
	static UAsyncFunctionResultString* CreateDisplacedMesh(
#endif
		const FString& ContentPath, const FString& MaterialAssetPath, const FString& DepthImagePath,
		float PlaneWidthCm = 200.0f, int32 Subdivisions = 128, float DisplacementStrengthCm = 25.0f);
};
