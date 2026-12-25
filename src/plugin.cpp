#include "ContainerList.h"

namespace
{
    // The game calls this to empty a container and roll its contents again, among others when its area resets. Actors have their own
    // version, which isn't touched
    struct ResetInventory
    {
        static void Thunk(RE::TESObjectREFR* a_ref, bool a_leveledOnly)
        {
            if (ContainerList::Contains(a_ref)) {
                SKSE::log::info("{:08X} kept its contents (the game wanted to reset it, leveled only: {})", a_ref->GetFormID(), a_leveledOnly);
                return;
            }
            original(a_ref, a_leveledOnly);
        }

        static void Install()
        {
            REL::Relocation<std::uintptr_t> table{ RE::TESObjectREFR::VTABLE[0] };
            original = table.write_vfunc(REL::Module::IsVR() ? 0x8B : 0x8A, Thunk);
        }

        static inline REL::Relocation<decltype(Thunk)> original;
    };

    // The chest a merchant sells from. If it never reset, they'd never get new stock
    bool IsMerchantChest(const RE::TESObjectREFR* a_ref)
    {
        const auto data = RE::TESDataHandler::GetSingleton();
        return data && std::ranges::any_of(data->GetFormArray<RE::TESFaction>(), [&](const RE::TESFaction* a_faction) {
            return a_faction && a_faction->vendorData.merchantContainer == a_ref;
        });
    }

    namespace Papyrus
    {
        constexpr auto SCRIPT = "PermanentContainerPlugin"sv;

        bool IsLoaded(RE::StaticFunctionTag*) { return true; }
        std::int32_t GetCount(RE::StaticFunctionTag*) { return ContainerList::GetCount(); }
        RE::BSFixedString GetContainerName(RE::StaticFunctionTag*, std::int32_t a_index) { return ContainerList::GetName(a_index); }
        RE::BSFixedString GetPlace(RE::StaticFunctionTag*, std::int32_t a_index) { return ContainerList::GetPlace(a_index); }
        std::int32_t IndexOf(RE::StaticFunctionTag*, RE::TESObjectREFR* a_ref) { return ContainerList::IndexOf(a_ref); }
        void RemoveAt(RE::StaticFunctionTag*, std::int32_t a_index) { ContainerList::RemoveAt(a_index); }
        bool IsMerchantChest(RE::StaticFunctionTag*, RE::TESObjectREFR* a_ref) { return a_ref && ::IsMerchantChest(a_ref); }

        bool Add(RE::StaticFunctionTag*, RE::TESObjectREFR* a_ref)
        {
            const auto base = a_ref ? a_ref->GetBaseObject() : nullptr;
            if (!base || !base->Is(RE::FormType::Container)) {
                return false;
            }
            ContainerList::Add(a_ref);
            return true;
        }

        bool Register(RE::BSScript::IVirtualMachine* a_vm)
        {
            // With true, the script gets the answer at once. Otherwise each call waits for the next frame, which adds up in a long list
            a_vm->RegisterFunction("IsLoaded", SCRIPT, IsLoaded, true);
            a_vm->RegisterFunction("GetCount", SCRIPT, GetCount, true);
            a_vm->RegisterFunction("GetContainerName", SCRIPT, GetContainerName, true);
            a_vm->RegisterFunction("GetPlace", SCRIPT, GetPlace, true);
            a_vm->RegisterFunction("IndexOf", SCRIPT, IndexOf, true);
            a_vm->RegisterFunction("Add", SCRIPT, Add);  // Fills the container, so this one waits for the game
            a_vm->RegisterFunction("RemoveAt", SCRIPT, RemoveAt, true);
            a_vm->RegisterFunction("IsMerchantChest", SCRIPT, IsMerchantChest, true);
            return true;
        }
    }
}

SKSEPluginLoad(const SKSE::LoadInterface* a_skse)
{
    SKSE::Init(a_skse);

    const auto save = SKSE::GetSerializationInterface();
    save->SetUniqueID('PCTR');
    save->SetSaveCallback(ContainerList::OnSave);
    save->SetLoadCallback(ContainerList::OnLoad);
    save->SetRevertCallback(ContainerList::OnRevert);

    SKSE::GetPapyrusInterface()->Register(Papyrus::Register);
    ResetInventory::Install();
    return true;
}
