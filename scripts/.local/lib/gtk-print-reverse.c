#define _GNU_SOURCE
#include <dlfcn.h>
#include <string.h>

typedef struct _GtkPrintSettings GtkPrintSettings;
typedef int gboolean;

GtkPrintSettings *gtk_print_settings_new(void) {
    static GtkPrintSettings *(*real_new)(void);
    static void (*real_set_reverse)(GtkPrintSettings *, gboolean);
    if (!real_new)
        real_new = (GtkPrintSettings *(*)(void))dlsym(RTLD_NEXT, "gtk_print_settings_new");
    if (!real_set_reverse)
        real_set_reverse = (void (*)(GtkPrintSettings *, gboolean))dlsym(RTLD_NEXT, "gtk_print_settings_set_reverse");
    GtkPrintSettings *s = real_new ? real_new() : NULL;
    if (s && real_set_reverse)
        real_set_reverse(s, 1);
    return s;
}

void gtk_print_settings_set_printer(GtkPrintSettings *settings, const char *printer) {
    static void (*real_set_printer)(GtkPrintSettings *, const char *);
    static void (*real_set_reverse)(GtkPrintSettings *, gboolean);
    if (!real_set_printer)
        real_set_printer = (void (*)(GtkPrintSettings *, const char *))dlsym(RTLD_NEXT, "gtk_print_settings_set_printer");
    if (!real_set_reverse)
        real_set_reverse = (void (*)(GtkPrintSettings *, gboolean))dlsym(RTLD_NEXT, "gtk_print_settings_set_reverse");
    if (real_set_printer)
        real_set_printer(settings, printer);
    if (real_set_reverse)
        real_set_reverse(settings, printer && strcmp(printer, "L130-Series") == 0);
}
