import site
import sys
from pathlib import Path

# Editable finders must run before the image's regular package imports.
if site.ENABLE_USER_SITE:
    user_site = Path(site.getusersitepackages()).resolve()
    user_finders = []
    for finder in sys.meta_path[:]:
        name = getattr(finder, "__module__", "")
        module = sys.modules.get(name)
        path = getattr(module, "__file__", None)
        if (
            name.startswith("__editable___")
            and path
            and Path(path).resolve().is_relative_to(user_site)
        ):
            sys.meta_path.remove(finder)
            user_finders.append(finder)
    sys.meta_path[:0] = user_finders
