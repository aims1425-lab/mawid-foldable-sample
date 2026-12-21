package sa.sample.mawid;

import android.app.Activity;
import android.app.LocaleManager;
import android.os.Build;
import android.os.Bundle;
import android.os.LocaleList;

/** Fictional sample app («موعد — تطبيق افتراضي»). Defects are planted on purpose for a QA demo.
 *  `am start -n sa.sample.mawid/.MainActivity --es locale ar-SA` sets the app language (Android 13+). */
public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        String tag = getIntent().getStringExtra("locale");
        if (tag != null && Build.VERSION.SDK_INT >= 33) {
            LocaleManager lm = getSystemService(LocaleManager.class);
            if (!LocaleList.forLanguageTags(tag).equals(lm.getApplicationLocales())) {
                lm.setApplicationLocales(LocaleList.forLanguageTags(tag));
            }
        }
        setContentView(R.layout.main);
    }
}
