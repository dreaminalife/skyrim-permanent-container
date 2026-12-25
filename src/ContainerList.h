#pragma once

// The permanent containers. They're kept in SKSE's part of the save by form ID, so a container counts as permanent even while the
// game doesn't have it in memory
namespace ContainerList
{
    std::int32_t GetCount();
    std::string  GetName(std::int32_t a_index);
    std::string  GetPlace(std::int32_t a_index);

    // -1 if it isn't permanent
    std::int32_t IndexOf(const RE::TESObjectREFR* a_ref);
    bool         Contains(const RE::TESObjectREFR* a_ref);

    void Add(RE::TESObjectREFR* a_ref);
    void RemoveAt(std::int32_t a_index);

    void OnSave(SKSE::SerializationInterface* a_save);
    void OnLoad(SKSE::SerializationInterface* a_save);
    void OnRevert(SKSE::SerializationInterface* a_save);
}
