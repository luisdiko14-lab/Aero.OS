#include <QApplication>
#include <QWidget>
#include <QPushButton>
#include <QLabel>
#include <QHBoxLayout>
#include <QVBoxLayout>
#include <QGridLayout>
#include <QFrame>
#include <QProcess>
#include <QScreen>
#include <QShowEvent>
#include <QGuiApplication>
#include <QStandardPaths>
#include <QStringList>
#include <QDateTime>
#include <QTimer>

class AeroShell final : public QWidget {
    Q_OBJECT
public:
    AeroShell() {
        setWindowFlags(Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::Tool);
        setAttribute(Qt::WA_TranslucentBackground);
        setObjectName("dock");
        setStyleSheet(R"(
            QWidget#dock { background: rgba(8,18,34,225); border: 1px solid rgba(75,170,255,160); border-radius: 22px; }
            QPushButton { color: #eaf6ff; background: rgba(24,54,86,190); border: 1px solid rgba(88,177,255,110); border-radius: 13px; padding: 9px 13px; font-size: 14px; }
            QPushButton:hover { background: rgba(20,126,220,230); }
            QLabel { color: #eaf6ff; font-size: 14px; }
            QFrame#launcher { background: rgba(5,13,27,248); border: 1px solid #258ee8; }
            QFrame#startMenu { background: rgba(5,13,27,246); border: 1px solid #258ee8; border-radius: 22px; }
        )");
        auto *layout = new QHBoxLayout(this);
        layout->setContentsMargins(12, 8, 12, 8);
        layout->setSpacing(7);
        auto *brand = new QLabel("✦ AERO");
        brand->setStyleSheet("color:#65c4ff;font-weight:700;padding:0 8px;");
        layout->addWidget(brand);
        auto *start = new QPushButton("Start");
        auto *apps = new QPushButton("All Apps");
        layout->addWidget(start);
        layout->addWidget(apps);
        addAppButton(layout, "Files", "thunar");
        addAppButton(layout, "Browser", "firefox-esr");
        addAppButton(layout, "Terminal", "qterminal");
        addAppButton(layout, "Notes", "mousepad");
        addAppButton(layout, "Settings", "xfce4-settings-manager");
        layout->addWidget(new QLabel("Aero OS Lite"));
        clockLabel = new QLabel;
        clockLabel->setStyleSheet("color:#8bcfff;font-weight:600;padding:0 8px;");
        layout->addWidget(clockLabel);
        auto *clockTimer = new QTimer(this);
        connect(clockTimer, &QTimer::timeout, this, [this] { clockLabel->setText(QDateTime::currentDateTime().toString("ddd  hh:mm")); });
        clockTimer->start(1000);
        clockLabel->setText(QDateTime::currentDateTime().toString("ddd  hh:mm"));
        buildStartMenu();
        buildFullLauncher();
        connect(start, &QPushButton::clicked, this, &AeroShell::toggleStartMenu);
        connect(apps, &QPushButton::clicked, this, &AeroShell::toggleLauncher);
        reposition();
    }
protected:
    void showEvent(QShowEvent *event) override { QWidget::showEvent(event); reposition(); }
private:
    QFrame *launcher = nullptr;
    QFrame *startMenu = nullptr;
    QLabel *clockLabel = nullptr;
    bool commandAvailable(const QString &command) const {
        return !QStandardPaths::findExecutable(command.section(' ', 0, 0)).isEmpty();
    }
    void addAppButton(QHBoxLayout *layout, const QString &label, const QString &command) {
        if (!commandAvailable(command)) return;
        auto *button = new QPushButton(label);
        layout->addWidget(button);
        connect(button, &QPushButton::clicked, this, [this, command] { launch(command); });
    }
    void addLauncherItem(QGridLayout *grid, const QString &label, const QString &command, int index) {
        auto *button = new QPushButton(label);
        button->setMinimumHeight(64);
        grid->addWidget(button, 1 + index / 4, index % 4);
        connect(button, &QPushButton::clicked, this, [this, command] {
            launch(command);
            launcher->hide();
        });
    }
    void buildFullLauncher() {
        launcher = new QFrame(nullptr, Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::Tool);
        launcher->setObjectName("launcher");
        launcher->setStyleSheet("QFrame#launcher{background:rgba(5,13,27,248);border:1px solid #258ee8;} QPushButton{color:#eaf6ff;background:rgba(24,54,86,210);border:1px solid #276ca8;border-radius:12px;padding:14px;font-size:15px;} QPushButton:hover{background:#126fbd;} QLabel{color:#eaf6ff;}");
        auto *grid = new QGridLayout(launcher);
        grid->setContentsMargins(48, 40, 48, 40);
        grid->setHorizontalSpacing(18);
        grid->setVerticalSpacing(18);
        auto *heading = new QLabel("A E R O   /   ALL APPLICATIONS");
        heading->setStyleSheet("font-size:26px;font-weight:700;color:#65c4ff;padding:12px;");
        grid->addWidget(heading, 0, 0, 1, 4);
        const QStringList names{"Files","Web Browser","Terminal","Text Editor","Office","Media Player","Image Editor","System Monitor","Install Aero OS","Debian Installer","Text Installer","Display Settings","Network Settings","Bluetooth","Visual Effects","Recovery","System Updates"};
        const QStringList commands{"thunar","firefox-esr","qterminal","mousepad","libreoffice","vlc","gimp","htop","aero-install","aero-install-debian","qterminal -e aero-install-terminal","xfce4-settings-manager","nm-connection-editor","blueman-manager","aero-effects-settings","aero-recovery gui","aero-update"};
        int launcherIndex = 0;
        for (int appIndex=0;appIndex<names.size();++appIndex) {
            if (!commandAvailable(commands[appIndex])) continue;
            addLauncherItem(grid,names[appIndex],commands[appIndex],launcherIndex++);
        }
        auto *close = new QPushButton("Close launcher");
        grid->addWidget(close, 1 + launcherIndex / 4, launcherIndex % 4);
        connect(close, &QPushButton::clicked, launcher, &QWidget::hide);
        launcher->hide();
    }
    void buildStartMenu() {
        startMenu = new QFrame(nullptr, Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::Tool);
        startMenu->setObjectName("startMenu");
        startMenu->setStyleSheet("QFrame#startMenu{background:rgba(5,13,27,246);border:1px solid #258ee8;border-radius:22px;} QPushButton{color:#eaf6ff;background:rgba(24,54,86,210);border:1px solid #276ca8;border-radius:11px;padding:11px;text-align:left;} QPushButton:hover{background:#126fbd;} QLabel{color:#eaf6ff;}");
        auto *box = new QVBoxLayout(startMenu);
        box->setContentsMargins(20,18,20,18);
        auto *title = new QLabel("✦  AERO OS LITE");
        title->setStyleSheet("font-size:20px;font-weight:700;color:#65c4ff;padding:8px;");
        box->addWidget(title);
        const QStringList names{"Files","Browser","Terminal","Text Editor","Settings","Visual Effects","Recovery","System Updates","Install Aero OS","Debian Installer","Text Installer","Power options"};
        const QStringList commands{"thunar","firefox-esr","qterminal","mousepad","xfce4-settings-manager","aero-effects-settings","aero-recovery gui","aero-update","aero-install","aero-install-debian","qterminal -e aero-install-terminal","xfce4-session-logout"};
        for (int appIndex=0;appIndex<names.size();++appIndex) {
            if (!commandAvailable(commands[appIndex])) continue;
            auto *button = new QPushButton(names[appIndex]);
            box->addWidget(button);
            connect(button,&QPushButton::clicked,this,[this,command=commands[appIndex]] { launch(command); startMenu->hide(); });
        }
        auto *all = new QPushButton("View all applications  →");
        box->addWidget(all);
        connect(all,&QPushButton::clicked,this,[this] { startMenu->hide(); toggleLauncher(); });
        startMenu->resize(380,590);
        startMenu->hide();
    }
    void launch(const QString &command) { QProcess::startDetached("/bin/sh", {"-lc", command}); }
    void reposition() {
        auto *primary = QGuiApplication::primaryScreen();
        if (!primary) return;
        const QRect area = primary->availableGeometry();
        setGeometry(area.center().x()-350, area.bottom()-76, 700, 62);
        if (launcher) launcher->setGeometry(primary->geometry());
        if (startMenu) startMenu->move(area.center().x()-350, area.bottom()-670);
    }
    void toggleStartMenu() {
        if (!startMenu) return;
        launcher->hide();
        startMenu->isVisible() ? startMenu->hide() : startMenu->show();
        startMenu->raise();
    }
    void toggleLauncher() {
        if (!launcher) return;
        startMenu->hide();
        launcher->isVisible() ? launcher->hide() : launcher->showFullScreen();
        launcher->raise();
    }
};
int main(int argc, char **argv) {
    QApplication app(argc, argv);
    QApplication::setApplicationName("Aero OS Lite");
    AeroShell shell;
    shell.show();
    return app.exec();
}
#include "main.moc"
