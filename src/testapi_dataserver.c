/* Print the data server URL after each change in a single GMT session. */
#include "gmt_dev.h"

int main (int argc, char *argv[]) {
	int k, error = GMT_NOERROR;
	struct GMTAPI_CTRL *API = GMT_Create_Session (argv[0], 0U, GMT_SESSION_NOHISTORY, NULL);

	if (!API) return EXIT_FAILURE;
	for (k = 1; k < argc; k++) {
		if ((error = GMT_Set_Default (API, "GMT_DATA_SERVER", argv[k]))) break;
		puts (gmt_dataserver_url (API));
	}
	if (GMT_Destroy_Session (API)) return EXIT_FAILURE;
	return error;
}
