// SPDX-FileCopyrightText: 2026 Cutefish Spotlight Contributors
// SPDX-License-Identifier: BSD-3-Clause

#include <memory>
#include <string>
#include <string_view>

#include "base/dbus.h"
#include "search_engine.h"
#include "spotlight_window.h"
#include "ui/application.h"

namespace {

constexpr const char* kServiceName = "org.cutefish.Spotlight";
constexpr const char* kObjectPath = "/Spotlight";
constexpr const char* kInterfaceName = "org.cutefish.Spotlight";

enum class LaunchMode {
    Show,
    Toggle,
    Hide,
    Daemon,
};

LaunchMode parseMode(int argc, char** argv)
{
    for (int i = 1; i < argc; ++i) {
        std::string_view arg(argv[i]);
        if (arg == "--toggle")
            return LaunchMode::Toggle;
        if (arg == "--hide")
            return LaunchMode::Hide;
        if (arg == "--daemon")
            return LaunchMode::Daemon;
        if (arg == "--show")
            return LaunchMode::Show;
    }
    return LaunchMode::Show;
}

class SpotlightController
{
public:
    SpotlightController(cutefish::ui::Application& app, bool daemonMode)
        : m_app(app)
        , m_daemonMode(daemonMode)
        , m_searchEngine(app.loop())
    {
        if (auto* bus = app.sessionBus()) {
            m_dbusObject = std::make_unique<cutefish::base::dbus::Object>(
                bus, kObjectPath, kInterfaceName);
            m_dbusObject->addMethod("Show", [this] { show(); });
            m_dbusObject->addMethod("Hide", [this] { hide(); });
            m_dbusObject->addMethod("Toggle", [this] { toggle(); });
            m_dbusObject->publish();
        }
    }

    void show()
    {
        if (m_window) {
            if (m_window->isClosing()) {
                m_window.reset();
            } else {
                m_window->activate();
                return;
            }
        }

        m_window = std::make_unique<spotlight::SpotlightWindow>(m_searchEngine, true);

        m_window->onDismissed = [this] {
            m_app.loop().post([this] {
                m_window.reset();
                if (!m_daemonMode)
                    m_app.quit(0);
            });
        };
        m_window->openAnimated();
    }

    void hide()
    {
        if (m_window)
            m_window->closeAnimated();
    }

    void toggle()
    {
        if (m_window && !m_window->isClosing())
            hide();
        else
            show();
    }

    cutefish::ui::Application& m_app;
    bool m_daemonMode = false;
    spotlight::SearchEngine m_searchEngine;
    std::unique_ptr<cutefish::base::dbus::Object> m_dbusObject;
    std::unique_ptr<spotlight::SpotlightWindow> m_window;
};

} // namespace

int main(int argc, char** argv)
{
    cutefish::ui::Application app(argc, argv);
    app.setApplicationId("cutefish-spotlight");

    const LaunchMode mode = parseMode(argc, argv);

    // Single-instance handoff over D-Bus when a session bus is available.
    if (auto* bus = app.sessionBus()) {
        if (!bus->requestName(kServiceName)) {
            cutefish::base::dbus::Proxy proxy(bus, kServiceName, kObjectPath, kInterfaceName);
            if (mode == LaunchMode::Hide)
                proxy.call("Hide");
            else if (mode == LaunchMode::Toggle)
                proxy.call("Toggle");
            else
                proxy.call("Show");
            return 0;
        }
    }

    if (mode == LaunchMode::Hide)
        return 0;

    SpotlightController controller(app, mode == LaunchMode::Daemon);
    if (mode != LaunchMode::Daemon)
        controller.show();

    return app.run();
}