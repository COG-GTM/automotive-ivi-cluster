cmake_minimum_required(VERSION 3.16)

project(ivi_hello VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick WebSockets)


qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appivi_hello
    main.cpp
)

qt_add_qml_module(appivi_hello
    URI ivi_hello
    QML_FILES
        Main.qml
        QML_FILES Speedometer.qml
        QML_FILES LinearGauge.qml
        QML_FILES CenterPanel.qml
        QML_FILES StatusBar.qml
        QML_FILES WarningLight.qml
        QML_FILES TelltalePanel.qml
        QML_FILES AdasPanel.qml
        QML_FILES
        QML_FILES EqsDial.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appivi_hello PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appivi_hello
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appivi_hello PRIVATE Qt6::Quick Qt6::WebSockets)

install(TARGETS appivi_hello
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
