#include <QApplication>
#include <QWidget>
#include <QPushButton>
#include <QLabel>
#include <QVBoxLayout>
#include <QHBoxLayout>
#include <QGridLayout>
#include <QFrame>
#include <QProcess>
#include <QScreen>
#include <QGuiApplication>
#include <QMouseEvent>

class AeroShell final : public QWidget {
    Q_OBJECT
public:
    AeroShell() {
        setWindowFlags(Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::Tool);
        setAttribute(Qt::WA_TranslucentBackground);
        setObjectName("dock");
        setStyleSheet(R"(
            QWidget#dock { background: rgba(8,18,34,220); border: 1px solid rgba(75,170,255,150); border-radius: 22px; }
            QPushButton { color: #eaf6ff; background: rgba(24,54,86,190); border: 1px solid rgba(88,177,255,100); border-radius: 13px; padding: 10px 16px; font-size: 14px; }
            QPushButton:hover { background: rgba(20,126,220,220); }
            QLabel { color: #eaf6ff; font-size: 14px; }
            QFrame#launcher { background: rgba(5,13,27,245); border: 1px solid #258ee8; border-radius: 24px; }
        )");
        auto *layout = new QHBoxLayout(this);
        layout->setContentsMargins(12, 8, 12, 8);
        layout->setSpacing(8);
        auto *brand = new QLabel("✦ AERO");
        brand->setStyleSheet("color:#65c4ff;font-weight:700;padding:0 8px;");
        layout->addWidget(brand);
        auto *launcherButton = new QPushButton("Apps");
        layout->addWidget(launcherButton);
        addAppButton(layout, "Files", "thunar");
        addAppButton(layout, "Browser", "firefox-esr");
        addAppButton(layout, "Terminal", "qterminal");
        addAppButton(layout, "Notes", "mousepad");
        addAppButton(layout, "Settings", "xfce4-settings-manager");
        auto *clock = new QLabel("Aero OS Lite");
        layout->addWidget(clock);
        connect(launcherButton, &QPushButton::clicked, this, &AeroShell::toggleLauncher);
        reposition();
        launcher = new QFrame(nullptr, Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::Tool);
        launcher->setObjectName("launcher");
        launcher->setStyleSheet("QFrame#launcher{background:rgba(5,13,27,248);border:1px solid #258ee8;border-radius:24px;} QPushButton{color:#eaf6ff;background:rgba(24,54,86,210);border:1px solid #276ca8;border-radius:12px;padding:14px;font-size:15px;} QPushButton:hover{background:#126fbd;} QLabel{color:#eaf6ff;}");
        auto *grid = new QGridLayout(launcher);
        auto *heading = new QLabel("A E R O   /   APPLICATIONS");
        heading->setStyleSheet("font-size:22px;font-weight:700;color:#65c4ff;padding:12px;");
        grid->addWidget(heading, 0, 0, 1, 3);
        const QStringList names{"Files","Web Browser","Terminal","Text Editor","Office","Media Player","Image Editor","System Monitor"};
        const QStringList commands{"thunar","firefox-esr","qterminal","mousepad","libreoffice","vlc","gimp","htop"};
        for (int i=0;i<names.size();++i) {
            auto *button = new QPushButton(names[i]);
            grid->addWidget(button, 1+i/3, i%3);
            connect(button, &QPushButton::clicked, this, [this, command=commands[i]] { launch(command); launcher->hide(); });
        }
        auto *close = new QPushButton("Close");
        grid->addWidget(close, 4, 2);
        connect(close, &QPushButton::clicked, launcher, &QWidget::hide);
        launcher->resize(650, 390);
        launcher->hide();
    }

protected:
    void showEvent(QShowEvent *event) override { QWidget::showEvent(event); reposition(); }
    void resizeEvent(QResizeEvent *event) override { QWidget::resizeEvent(event); reposition(); }

private:
    QFrame *launcher = nullptr;
    void addAppButton(QHBoxLayout *layout, const QString &label, const QString &command) {
        auto *button = new QPushButton(label);
        layout->addWidget(button);
        connect(button, &QPushButton::clicked, this, [this, command] { launch(command); });
    }
    void launch(const QString &command) {
        QProcess::startDetached("/bin/sh", {"-lc", command});
    }
    void reposition() {
        if (!screen()) return;
        const QRect area = QGuiApplication::primaryScreen()->availableGeometry();
        setGeometry(area.center().x()-310, area.bottom()-76, 620, 62);
        if (launcher) launcher->move(area.center().x()-325, area.center().y()-195);
    }
    void toggleLauncher() {
        if (!launcher) return;
        launcher->isVisible() ? launcher->hide() : launcher->show();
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
