#include "ContainerList.h"

namespace
{
    struct Entry
    {
        RE::FormID  id;
        std::string name;  // Kept, since a container far away can't always be asked for its name or place
        std::string place;
    };

    constexpr std::uint32_t RECORD = 'PCLS';
    constexpr std::uint32_t VERSION = 1;
    constexpr std::uint32_t MAX_TEXT = 1024;

    std::vector<Entry> entries;
    std::shared_mutex  lock;  // The game resets containers from its loading threads too

    std::int32_t Find(RE::FormID a_id)
    {
        const auto it = std::ranges::find(entries, a_id, &Entry::id);
        return it == entries.end() ? -1 : static_cast<std::int32_t>(it - entries.begin());
    }

    bool IsIndex(std::int32_t a_index)
    {
        return a_index >= 0 && a_index < static_cast<std::int32_t>(entries.size());
    }

    std::string TextOr(const char* a_text, const char* a_fallback)
    {
        return a_text && *a_text ? a_text : a_fallback;
    }

    std::string DescribePlace(const RE::TESObjectREFR* a_ref)
    {
        std::string place;
        if (const auto cell = a_ref->GetParentCell(); cell && cell->IsInteriorCell()) {
            place = TextOr(cell->GetFullName(), "");
        }
        if (const auto location = a_ref->GetCurrentLocation(); place.empty() && location) {
            place = TextOr(location->GetFullName(), "");
        }
        if (const auto world = a_ref->GetWorldspace(); place.empty() && world) {
            place = TextOr(world->GetFullName(), "");
        }
        return place.empty() ? "Unknown place" : place;
    }

    void WriteText(SKSE::SerializationInterface* a_save, const std::string& a_text)
    {
        const auto length = (std::min)(static_cast<std::uint32_t>(a_text.size()), MAX_TEXT);  // In brackets, since Windows has a macro named min
        a_save->WriteRecordData(length);
        if (length > 0) {
            a_save->WriteRecordData(a_text.data(), length);
        }
    }

    bool ReadText(SKSE::SerializationInterface* a_save, std::string& a_text)
    {
        std::uint32_t length = 0;
        if (a_save->ReadRecordData(length) != sizeof(length) || length > MAX_TEXT) {
            return false;
        }
        a_text.resize(length);
        return length == 0 || a_save->ReadRecordData(a_text.data(), length) == length;
    }
}

namespace ContainerList
{
    std::int32_t GetCount()
    {
        std::shared_lock guard(lock);
        return static_cast<std::int32_t>(entries.size());
    }

    std::string GetName(std::int32_t a_index)
    {
        std::shared_lock guard(lock);
        return IsIndex(a_index) ? entries[a_index].name : "";
    }

    std::string GetPlace(std::int32_t a_index)
    {
        std::shared_lock guard(lock);
        return IsIndex(a_index) ? entries[a_index].place : "";
    }

    std::int32_t IndexOf(const RE::TESObjectREFR* a_ref)
    {
        if (!a_ref) {
            return -1;
        }
        std::shared_lock guard(lock);
        return Find(a_ref->GetFormID());
    }

    bool Contains(const RE::TESObjectREFR* a_ref)
    {
        return IndexOf(a_ref) >= 0;
    }

    void Add(RE::TESObjectREFR* a_ref)
    {
        // The game fills a container the first time something looks inside. Do it now, so its own loot is in it from here on
        static_cast<void>(a_ref->GetInventoryChanges());

        Entry entry{ a_ref->GetFormID(), TextOr(a_ref->GetDisplayFullName(), "Container"), DescribePlace(a_ref) };
        std::unique_lock guard(lock);
        if (Find(entry.id) < 0) {
            SKSE::log::info("{:08X} ({}, {}) is now permanent", entry.id, entry.name, entry.place);
            entries.push_back(std::move(entry));
        }
    }

    void RemoveAt(std::int32_t a_index)
    {
        std::unique_lock guard(lock);
        if (IsIndex(a_index)) {
            SKSE::log::info("{:08X} ({}) is no longer permanent", entries[a_index].id, entries[a_index].name);
            entries.erase(entries.begin() + a_index);
        }
    }

    void OnSave(SKSE::SerializationInterface* a_save)
    {
        std::shared_lock guard(lock);
        if (!a_save->OpenRecord(RECORD, VERSION)) {
            SKSE::log::error("The permanent containers couldn't be saved");
            return;
        }
        a_save->WriteRecordData(static_cast<std::uint32_t>(entries.size()));
        for (const auto& entry : entries) {
            a_save->WriteRecordData(entry.id);
            WriteText(a_save, entry.name);
            WriteText(a_save, entry.place);
        }
    }

    void OnLoad(SKSE::SerializationInterface* a_save)
    {
        std::unique_lock guard(lock);
        entries.clear();
        std::uint32_t type, version, length;
        while (a_save->GetNextRecordInfo(type, version, length)) {
            if (type != RECORD || version != VERSION) {
                continue;
            }
            std::uint32_t count = 0;
            a_save->ReadRecordData(count);
            for (std::uint32_t i = 0; i < count; ++i) {
                Entry entry;
                if (a_save->ReadRecordData(entry.id) != sizeof(entry.id) || !ReadText(a_save, entry.name) || !ReadText(a_save, entry.place)) {
                    SKSE::log::error("The list of permanent containers in this save is damaged after {} of {}", i, count);
                    break;
                }
                RE::FormID id = 0;
                if (a_save->ResolveFormID(entry.id, id)) {  // The load order can have changed
                    entry.id = id;
                    entries.push_back(std::move(entry));
                } else {
                    SKSE::log::warn("{:08X} ({}, {}) is gone, its mod was removed", entry.id, entry.name, entry.place);
                }
            }
        }
        SKSE::log::info("Loaded {} permanent containers", entries.size());
    }

    void OnRevert(SKSE::SerializationInterface*)
    {
        std::unique_lock guard(lock);
        entries.clear();
    }
}
