package study.jsp.tags;

import jakarta.servlet.jsp.tagext.SimpleTagSupport;
import java.io.IOException;
import java.util.Locale;

public class ElapsedTag extends SimpleTagSupport {
    private long seconds;

    public void setSeconds(long seconds) {
        this.seconds = seconds;
    }

    public static String format(long seconds) {
        if (seconds < 0) {
            throw new IllegalArgumentException("Elapsed time must be nonnegative");
        }
        return String.format(Locale.ROOT, "%d:%02d", seconds / 60, seconds % 60);
    }

    @Override
    public void doTag() throws IOException {
        getJspContext().getOut().write(format(seconds));
    }
}
