// Trivial test that proves the command-line build and test pipeline works (see D-019).

#include "Misc/AutomationTest.h"

#if WITH_DEV_AUTOMATION_TESTS

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FAigenticARPGSmokePipelineTest, "AigenticARPG.Smoke.Pipeline",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::ProductFilter)

bool FAigenticARPGSmokePipelineTest::RunTest(const FString& Parameters)
{
	TestTrue(TEXT("Pipeline runs"), true);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
