<div align="center">

<a href="https://payam-resan.com">
  <img src=".github/assets/logo.svg" width="64" height="64" alt="پیام رسان">
</a>

<h1>نمونه‌کدهای curl وب‌سرویس پیام رسان</h1>

اتصال به وب‌سرویس <a href="https://payam-resan.com"><b>پنل پیامکی پیام رسان</b></a> با curl<br>
یک اسکریپت قابل اجرا به‌ازای هر متد سرویس

[![API](https://img.shields.io/badge/API-V3%20%26%20V4-0a7cbd)](https://payam-resan.com)
[![curl](https://img.shields.io/badge/curl-7.18%2B-073551)](https://curl.se)
[![jq](https://img.shields.io/badge/jq-1.6%2B-3b7dd8)](https://jqlang.github.io/jq/)
[![License](https://img.shields.io/badge/license-MIT-6e7781)](LICENSE)

<b>فارسی</b> · <a href="README.en.md">English</a>

</div>

<sub>دنبال زبان دیگری هستید؟ همین نمونه‌ها برای زبان‌های دیگر هم در
[github.com/Mojeshahr](https://github.com/Mojeshahr) هست.</sub>

---

## شروع سریع

```bash
git clone https://github.com/Mojeshahr/curl-sms-webservice.git
cd curl-sms-webservice

export PAYAM_RESAN_API_KEY='123456-XXXXXXXXXXXXXXX'
export PAYAM_RESAN_SENDER='30004040'

./examples/v3/account-info.sh
./examples/v4/get-account-info.sh
```

با `account-info.sh` شروع کنید: چیزی ارسال نمی‌کند، اعتباری مصرف نمی‌کند، و
اگر جواب داد یعنی کلید و اتصال هر دو سالم‌اند.

## این مخزن پیش از هر زبان دیگری به درد می‌خورد

وقتی ارسال کار نمی‌کند، اولین سؤال این است که مشکل از کد شماست یا از حساب و
شبکه. یک `curl` جواب می‌دهد و بحث را تمام می‌کند. برای همین اینجا مخزن جداگانه
دارد و در همه زبان‌ها یک تب `curl` کنار نمونه هر متد نشسته است.

مخاطب دومش هم کسی است که اصلاً زبان برنامه‌نویسی وسط نیست: یک اسکریپت در cron،
یک هوک در CI، یا یک خط در سرور مانیتورینگ که باید هشدار بفرستد.

## چرا jq یک وابستگی است

قاعده این مخزن‌ها «بدون وابستگی» است و اینجا یک استثنا دارد. شل هیچ پارسر JSON
ندارد. جایگزینش `grep` روی متن پاسخ است که روش غلطی است و کپی‌شدنش بدتر: با یک
فاصله یا ترتیب متفاوت فیلدها بی‌صدا خراب می‌شود.

پس `jq` می‌آید، همان‌طور که مخزن جاوا Gson را گرفت. یک وابستگی، سرشناس، و
نصبش یک دستور است:

```bash
sudo apt install jq       # دبیان و اوبونتو
sudo dnf install jq       # فدورا و RHEL
brew install jq           # مک
```

روی ویندوز اگر `jq` ندارید، مخزن
[powershell-sms-webservice](https://github.com/Mojeshahr/powershell-sms-webservice)
همین کارها را با `Invoke-RestMethod` و بدون هیچ ابزار بیرونی انجام می‌دهد.

## متدهای نسخه ۳ (V3)

جدول زیر متدهای پشتیبانی‌شده در V3 و نمونه‌های [examples/v3/](examples/v3/)
را نشان می‌دهد. نشانی پایه این نسخه `https://www.payam-resan.com/api/V3` است.

<div dir="rtl">

| نمونه | متد | کار |
|---|---|---|
| [account-info.sh](examples/v3/account-info.sh) | `AccountInfo` | اعتبار و خطوط فعال |
| [send.sh](examples/v3/send.sh) | `Send` | ارسال ساده با `GET` |
| [send-bulk.sh](examples/v3/send-bulk.sh) | `SendBulk` | یک متن به چند گیرنده، با شناسه پی‌گیری |
| [send-multiple.sh](examples/v3/send-multiple.sh) | `SendMultiple` | متن جدا برای هر گیرنده |
| [token-list.sh](examples/v3/token-list.sh) | `TokenList` | فهرست قالب‌ها |
| [send-token-single.sh](examples/v3/send-token-single.sh) | `SendTokenSingle` | ارسال قالب به یک شماره |
| [send-token-single-get.sh](examples/v3/send-token-single-get.sh) | `SendTokenSingle` | همان، با `GET` |
| [send-token-single-concat-param.sh](examples/v3/send-token-single-concat-param.sh) | `SendTokenSingleConcatParam` | مقادیر قالب در رشته `p` با جداکننده نقطه‌ویرگول |
| [send-token-single-concat-param-get.sh](examples/v3/send-token-single-concat-param-get.sh) | `SendTokenSingleConcatParam` | همان، با `GET` |
| [send-token-multi.sh](examples/v3/send-token-multi.sh) | `SendTokenMulti` | یک قالب، چند گیرنده |
| [status-by-id.sh](examples/v3/status-by-id.sh) | `StatusById` | وضعیت با شناسه سامانه |
| [status-by-user-trace-id.sh](examples/v3/status-by-user-trace-id.sh) | `StatusByUserTraceId` | وضعیت با شناسه خودتان |
| [get-inbox.sh](examples/v3/get-inbox.sh) | `GetInbox` | پیامک‌های رسیده |

</div>

## متدهای نسخه ۴ (V4)

نشانی پایه نسخه ۴، `https://www.payam-resan.com/uapi/v4` است. نام فیلدهای JSON
به‌صورت camelCase و شناسه پیام و پیگیری از نوع رشته‌اند؛ آن‌ها را به عدد تبدیل
نکنید. هزینه و اعتبار به ریال‌اند. ساختار نمونه‌ها همان curl، JSON درون اسکریپت
و jq نسخه ۳ است.

| نمونه | متد | کاربرد |
|---|---|---|
| [get-account-info.sh](examples/v4/get-account-info.sh) | `GetAccountInfo` | اعتبار و خطوط مجاز کلید |
| [get-token.sh](examples/v4/get-token.sh) | `GetToken` | قالب‌ها و وضعیت تأیید؛ توکن ورود تولید نمی‌کند |
| [send.sh](examples/v4/send.sh) | `Send` | ارسال متن با POST |
| [send-bulk.sh](examples/v4/send-bulk.sh) | `SendBulk` | یک متن به چند گیرنده |
| [send-multiple.sh](examples/v4/send-multiple.sh) | `SendMultiple` | متن جدا برای هر گیرنده؛ فقط سرور عملیاتی |
| [send-token-single.sh](examples/v4/send-token-single.sh) | `SendTokenSingle` | ارسال قالب با POST |
| [send-token-single-get.sh](examples/v4/send-token-single-get.sh) | `SendTokenSingle` | ارسال با GET و پارامترهای `P1` تا `P10` |
| [send-token-single-concat-param.sh](examples/v4/send-token-single-concat-param.sh) | `SendTokenSingleConcatParam` | مقادیر قالب در رشته `p` با جداکننده `;` |
| [send-token-single-concat-param-get.sh](examples/v4/send-token-single-concat-param-get.sh) | `SendTokenSingleConcatParam` | رشته `P` با حرف بزرگ در query |
| [send-token-multi.sh](examples/v4/send-token-multi.sh) | `SendTokenMulti` | ارسال قالب با شناسه پیگیری دلخواه |
| [send-otp.sh](examples/v4/send-otp.sh) | `SendOtp` | کد ۴ تا ۸ رقمی بدون قالب اختصاصی |
| [send-voice-otp.sh](examples/v4/send-voice-otp.sh) | `SendVoiceOtp` | خواندن کد با تماس صوتی |
| [status-by-id.sh](examples/v4/status-by-id.sh) | `StatusById` | گزارش با شناسه رشته‌ای پیام |
| [status-by-user-trace-id.sh](examples/v4/status-by-user-trace-id.sh) | `StatusByUserTraceId` | گزارش با شناسه رشته‌ای خودتان |
| [get-inbox.sh](examples/v4/get-inbox.sh) | `GetInbox` | ذخیره پیام‌های خوانده‌نشده پیش از پردازش؛ فیلد فرستنده `from` است |
| [phonebook-groups.sh](examples/v4/phonebook-groups.sh) | `phonebook/groups` | فهرست گروه‌ها |
| [phonebook-group.sh](examples/v4/phonebook-group.sh) | `phonebook/group` | ساخت گروه |
| [phonebook-group-with-contacts.sh](examples/v4/phonebook-group-with-contacts.sh) | `phonebook/group-with-contacts` | ساخت گروه همراه مخاطبان |
| [phonebook-contacts.sh](examples/v4/phonebook-contacts.sh) | `phonebook/contacts` | افزودن یا ویرایش مخاطبان و بررسی خطاهای ردیف‌ها |
| [phonebook-contacts-remove.sh](examples/v4/phonebook-contacts-remove.sh) | `phonebook/contacts/remove` | حذف مخاطبان گروه |
| [campaign-draft.sh](examples/v4/campaign-draft.sh) | `campaign/draft` | پیش‌نویس و برآورد هزینه، بدون ارسال |
| [campaign-draft-finalize.sh](examples/v4/campaign-draft-finalize.sh) | `campaign/draft/finalize` | نهایی‌سازی پیش‌نویس بررسی‌شده و آغاز ارسال |
| [campaign-submit.sh](examples/v4/campaign-submit.sh) | `campaign/submit` | ساخت و نهایی‌سازی در یک درخواست |
| [campaign-get.sh](examples/v4/campaign-get.sh) | `campaign/get` | پیشرفت و هزینه خالص |
| [campaign-search.sh](examples/v4/campaign-search.sh) | `campaign/search` | جست‌وجوی صفحه‌بندی‌شده کمپین‌ها |
| [campaign-recipients.sh](examples/v4/campaign-recipients.sh) | `campaign/recipients` | گیرندگان پس از `recipientsSeeded` برابر true |

در صورت نیاز `PAYAM_RESAN_TEMPLATE_KEY` را روی کلید قالب تأییدشده بگذارید.
برای عملیات بعدی مخاطبان یا کمپین، شناسه دریافتی را در `PAYAM_RESAN_GROUP_ID`
یا `PAYAM_RESAN_CAMPAIGN_ID` وارد کنید. زمان‌ها به وقت تهران و با قالب
`YYYY-MM-DDTHH:mm:ss`، بدون `Z` یا offset هستند؛ `sendTime: null` یعنی ارسال فوری.
پیش از نهایی‌سازی، `canAfford`، `readyToSubmit` و `issues` پیش‌نویس را بررسی کنید.

پاکت پاسخ نسخه ۴ شامل `success`، `errorCode`، `error`، `moreInfo` و `result` است.
خطای API برابر `20` سهمیه OTP است؛ محدودیت نرخ درخواست با HTTP `429` مشخص می‌شود.
در GET قالب، `P1` تا `P10` یا `P` با حرف بزرگ‌اند؛ در JSON نام‌ها با حرف کوچک‌اند.

## پیش از ارسال واقعی

یک سرور آزمایشی هست که مثل سرور عملیاتی جواب می‌دهد ولی پیامکی نمی‌فرستد و
اعتباری مصرف نمی‌کند. کافی است `V3` در نشانی را با `V3SandBox` عوض کنید.
متد `TokenList` در این محیط قالب‌های ساختگی برمی‌گرداند؛ برای قالب‌های واقعی حساب،
از سرور عملیاتی استفاده کنید. محیط آزمایشی هر کلیدی را می‌پذیرد و اعتبار و خطوط
ساختگی دارد؛ موفقیت در آن، معتبر بودن کلید عملیاتی را ثابت نمی‌کند.

برای نسخه ۴، نشانی پایه را به `https://www.payam-resan.com/uapi/v4/sandbox`
تغییر دهید. متد `SendMultiple` در این محیط ارائه نمی‌شود؛ درخواست آن را محلی بررسی کنید.

## زبان اسکریپت‌ها انگلیسی است

توضیح‌ها و پیام‌های خطای این فایل‌ها انگلیسی‌اند، برخلاف بقیه مخزن‌ها که فارسی
دارند. دلیلش سلیقه نیست: متن فارسی داخل اسکریپت شل در بسیاری از ترمینال‌ها و
از راه `ssh` به‌شکل نامفهوم درمی‌آید و ویرایش فایل را سخت می‌کند.

تنها جایی که فارسی هست، خودِ متن پیامک داخل بدنه JSON است، چون آن داده‌ای است
که واقعاً به سرویس می‌رود.

## چند نکته که وقت‌تان را می‌خرد

**کد وضعیت HTTP و فیلد `Success` را هر دو بررسی کنید.** همه عملیات V3 پاسخ‌های
`200`، `429` و `default` را مستند کرده‌اند. خطاهای HTTP ممکن است پاکت معمول را
نداشته باشند. موفقیت HTTP به‌تنهایی
موفقیت عملیات را ثابت نمی‌کند؛ وقتی پاکت وجود دارد، فیلد `Success` را بررسی کنید.

**پیام‌های ورودی را پیش از پردازش ذخیره کنید.** متد `GetInbox` پیام‌های بازگشتی را
برای همیشه حذف می‌کند. برای هر اجرا، `PAYAM_RESAN_INBOX_FILE` را روی مسیر یک فایل
جدید بگذارید. نمونه، پاسخ خام را پیش از پردازش در آن ذخیره می‌کند و فایل موجود را
بازنویسی نمی‌کند.

**سوییچ `--data-urlencode` را با `-d` عوض نکنید.** در `send.sh` این سوییچ متن
را دقیقاً یک بار encode می‌کند. اگر خودتان هم پیش از آن encode کنید، پیامک با
نویسه‌های `%D8` به گوشی می‌رسد.

**شماره گیرنده صفر ابتدایی ندارد.** یعنی `9121112222` یا با کد کشور
`989121112222`. شماره‌ای که با `9` یا `989` شروع نشود کد خطای `13` می‌گیرد.

**برای هر گیرنده یک `UserTraceId` یکتا بفرستید.** بعد از یک timeout، این تنها
راه فهمیدن این است که پیامک ثبت شده یا نه.

## امنیت کلید

کلید یک راز است و در `curl` دو خطر مخصوص خودش دارد.

کلید را در خط فرمان ننویسید. هر چیزی که در آرگومان‌ها بیاید در تاریخچه شل و در
فهرست پراسس‌های سیستم دیده می‌شود، یعنی هر کاربر دیگری روی همان ماشین می‌تواند
بخواندش. نمونه‌ها به همین دلیل از متغیر محیطی می‌خوانند.

و در محیط عملیاتی متد `Send` و واریانت `GET` قالب را کنار بگذارید. آنجا کلید
داخل نشانی می‌نشیند و در لاگ وب‌سرور و هدر `Referer` ثبت می‌شود.

اگر کلیدی لو رفت، از پنل یکی تازه بسازید. کلید حذف‌شده برنمی‌گردد.

## ساختار

<div dir="rtl">

| مسیر | چه چیزی دارد |
|---|---|
| `examples/v3/` | یک اسکریپت مستقل به‌ازای هر عملیات سرویس |
| `examples/v4/` | ارسال، OTP، گزارش، دفترچه تلفن و کمپین نسخه ۴ |
| `.env.example` | نمونه متغیرهای محیطی |

</div>

عدد `v3` در مسیر عمدی است. نسخه تازه سرویس یعنی پوشه `examples/v<n>/` تازه، و
پوشه موجود دست‌نخورده می‌ماند.

## مستندات و پشتیبانی

راهنمای کامل وب‌سرویس در [docs.payam-resan.com](https://docs.payam-resan.com)
است. توصیف ماشین‌خوان OpenAPI هم در
[sms-webservice-spec](https://github.com/Mojeshahr/sms-webservice-spec).

سؤال یا خطایی هست؟ [issue باز کنید](https://github.com/Mojeshahr/curl-sms-webservice/issues)
یا با [پشتیبانی](https://payam-resan.com) تماس بگیرید.

## مجوز

منتشرشده با مجوز MIT. متن کامل در [`LICENSE`](LICENSE).

<br>
<div align="center">
  <sub>
    <img src=".github/assets/logo.svg" width="16" height="16" alt="" align="top">
    &nbsp;<b>پنل پیامکی پیام رسان - موج شهر</b>&nbsp;
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mojeshahr-dark.svg">
      <img src=".github/assets/mojeshahr-light.svg" width="16" height="16" alt="" align="top">
    </picture>
  </sub>
  <br>
  <sub>
    <a href="https://payam-resan.com">payam-resan.com</a>
    &nbsp;·&nbsp;
    <a href="https://mojeshahr.ir">mojeshahr.ir</a>
  </sub>
</div>
