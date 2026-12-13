QT       += core gui network sql

greaterThan(QT_MAJOR_VERSION, 4): QT += widgets

CONFIG += c++17

INCLUDEPATH += . core widgets dialogs network data

# The following define makes your compiler emit warnings if you use
# any Qt feature that has been marked deprecated (the exact warnings
# depend on your compiler). Please consult the documentation of the
# deprecated API in order to know how to port your code away from it.
DEFINES += QT_DEPRECATED_WARNINGS

# You can also make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
# You can also select to disable deprecated APIs only up to a certain version of Qt.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

SOURCES += \
    ui/adduseritem.cpp \
    ui/applyfriend.cpp \
    ui/applyfrienditem.cpp \
    ui/applyfriendpage.cpp \
    ui/authfriendapply.cpp \
    ui/chatdatalist.cpp \
    ui/chatdialog.cpp \
    ui/chatinterface.cpp \
    data/chatthreaddata.cpp \
    ui/chatuserlist.cpp \
    ui/chatuserwidget.cpp \
    ui/chatitembase.cpp \
    ui/clickbutton.cpp \
    ui/clicklabel.cpp \
    ui/clickoncelabel.cpp \
    ui/contactuserlist.cpp \
    ui/contactuserwidget.cpp \
    ui/customizeedit.cpp \
    network/fileuploadmsg.cpp \
    ui/findfaildialog.cpp \
    ui/findsuccessdialog.cpp \
    ui/friendinfointerface.cpp \
    ui/friendlabel.cpp \
    core/global.cpp \
    ui/grouptipitem.cpp \
    network/httpmanager.cpp \
    ui/imageviewerdialog.cpp \
    ui/listitembase.cpp \
    ui/loadingdialog.cpp \
    data/loadlocaldata.cpp \
    ui/logindialog.cpp \
    ui/logineduserlist.cpp \
    ui/logineduserwidget.cpp \
    core/main.cpp \
    core/mainwindow.cpp \
    ui/messagetextedit.cpp \
    ui/offlinedialog.cpp \
    ui/registerdialog.cpp \
    ui/searchlist.cpp \
    ui/settingpage.cpp \
    data/sqlitemanager.cpp \
    ui/statewidget.cpp \
    network/tcpmsg.cpp \
    network/tcpthread.cpp \
    ui/timerbtn.cpp \
    core/userdata.cpp \
    data/usermanager.cpp

HEADERS += \
    ui/adduseritem.h \
    ui/applyfriend.h \
    ui/applyfrienditem.h \
    ui/applyfriendpage.h \
    ui/authfriendapply.h \
    ui/chatdatalist.h \
    ui/chatdialog.h \
    ui/chatinterface.h \
    data/chatthreaddata.h \
    ui/chatuserlist.h \
    ui/chatuserwidget.h \
    ui/chatitembase.h \
    ui/clickbutton.h \
    ui/clicklabel.h \
    ui/clickoncelabel.h \
    ui/contactuserlist.h \
    ui/contactuserwidget.h \
    ui/customizeedit.h \
    network/fileuploadmsg.h \
    ui/findfaildialog.h \
    ui/findsuccessdialog.h \
    ui/friendinfointerface.h \
    ui/friendlabel.h \
    core/global.h \
    ui/grouptipitem.h \
    network/httpmanager.h \
    ui/imageviewerdialog.h \
    ui/listitembase.h \
    ui/loadingdialog.h \
    data/loadlocaldata.h \
    ui/logindialog.h \
    ui/logineduserlist.h \
    ui/logineduserwidget.h \
    core/mainwindow.h \
    ui/messagetextedit.h \
    ui/offlinedialog.h \
    ui/registerdialog.h \
    ui/searchlist.h \
    ui/settingpage.h \
    core/singleton.h \
    data/sqlitemanager.h \
    ui/statewidget.h \
    network/tcpmsg.h \
    network/tcpthread.h \
    ui/timerbtn.h \
    core/userdata.h \
    data/usermanager.h

FORMS += \
    ui/adduseritem.ui \
    ui/applyfriend.ui \
    ui/applyfrienditem.ui \
    ui/applyfriendpage.ui \
    ui/authfriendapply.ui \
    ui/chatdialog.ui \
    ui/chatinterface.ui \
    ui/chatuserwidget.ui \
    ui/contactuserwidget.ui \
    ui/findfaildialog.ui \
    ui/findsuccessdialog.ui \
    ui/friendinfointerface.ui \
    ui/friendlabel.ui \
    ui/grouptipitem.ui \
    ui/loadingdialog.ui \
    ui/logindialog.ui \
    ui/logineduserwidget.ui \
    core/mainwindow.ui \
    ui/offlinedialog.ui \
    ui/registerdialog.ui \
    ui/settingpage.ui

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

RESOURCES += \
    rc.qrc

DISTFILES += \
    core/config.ini

# Copy config.ini to build directory so the executable can find it
QMAKE_POST_LINK += $$QMAKE_COPY $$shell_path($$PWD/core/config.ini) $$shell_path($$OUT_PWD/config.ini)
