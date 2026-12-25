-- include subprojects
includes("lib/commonlibsse-ng")

-- set project constants
set_project("PermanentContainer")
set_version("0.2.0")
set_languages("c++23")
set_warnings("allextra")

-- add common rules
add_rules("mode.debug", "mode.releasedbg")
add_rules("plugin.vsxmake.autoupdate")

-- define targets
target("PermanentContainer")
    add_rules("commonlibsse-ng.plugin", {
        name = "PermanentContainer",
        author = "dreaminalife",
        description = "Keeps chosen containers from being emptied when their area resets"
    })

    add_files("src/**.cpp")
    add_headerfiles("src/**.h")
    add_includedirs("src")
    set_pcxxheader("src/PCH.h")
