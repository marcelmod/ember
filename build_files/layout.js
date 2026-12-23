
{
    const emberDesktops = desktops();
    for (let i = 0; i < emberDesktops.length; ++i) {
        emberDesktops[i].wallpaperPlugin = "org.kde.image";
        emberDesktops[i].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
        emberDesktops[i].writeConfig("Image", "file:///usr/share/wallpapers/Ember");
    }

    const emberPanels = panels();
    for (let i = 0; i < emberPanels.length; ++i) {
        const launchers = emberPanels[i].widgets("org.kde.plasma.kickoff");
        for (let j = 0; j < launchers.length; ++j) {
            launchers[j].currentConfigGroup = ["General"];
            launchers[j].writeConfig("icon", "ember-logo");
        }
    }
}
